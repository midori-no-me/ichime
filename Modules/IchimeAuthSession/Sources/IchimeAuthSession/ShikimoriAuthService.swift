import CryptoKit
import Foundation
import IchimeUtils
import Keychain
import Observation
import ShikimoriKit

public actor ShikimoriAuthService {
  // MARK: Nested Types

  @MainActor
  @Observable
  public final class AccountState {
    // MARK: Properties

    public private(set) var accountName: String?

    private let publishAuthChange: AuthSession.PublishAuthChange

    @ObservationIgnored private var revision = 0

    // MARK: Lifecycle

    fileprivate init(accountName: String?, publishAuthChange: @escaping AuthSession.PublishAuthChange) {
      self.accountName = accountName
      self.publishAuthChange = publishAuthChange
    }

    // MARK: Functions

    fileprivate func updateAccountName(_ accountName: String?, revision: Int) {
      guard revision > self.revision else { return }

      self.revision = revision
      self.publishAuthChange {
        self.accountName = accountName
      }
    }
  }

  public enum RequestError: LocalizedError {
    case invalidResponse
    case invalidGrant
    case httpStatus(Int)

    // MARK: Computed Properties

    public var errorDescription: String? {
      switch self {
      case .invalidResponse: String(localized: "Шикимори вернул некорректный ответ при входе.")
      case .invalidGrant: String(localized: "Срок действия авторизации в Шикимори истёк. Войдите снова.")
      case .httpStatus(let code): String(localized: "Шикимори вернул статус-код \(code).")
      }
    }
  }

  private struct Tokens: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresAt: Date
  }

  private struct Credentials: Codable {
    let accountName: String
    let tokens: Tokens
  }

  private enum SignInError: LocalizedError {
    case invalidCallback

    // MARK: Computed Properties

    var errorDescription: String? {
      String(localized: "Шикимори не подтвердил вход. Попробуйте ещё раз.")
    }
  }

  // MARK: Static Properties

  private static let redirectURI = URL(string: "app.ichime:/oauth/shikimori")!
  private static let keychainAccount = "oauth-credentials"

  // MARK: Properties

  nonisolated public let account: AccountState

  private let clientID: String?
  private let keychain: Keychain
  private var credentials: Credentials?
  private var signInAttempt: UUID?
  private var refresh: (id: UUID, task: Task<String, any Error>)?
  private var accountRevision = 0

  // MARK: Computed Properties

  nonisolated public var canSignIn: Bool { self.clientID != nil }

  // MARK: Lifecycle

  @MainActor
  public init(clientID: String, publishAuthChange: @escaping AuthSession.PublishAuthChange = { update in update() }) {
    let clientID = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
    let keychain = Keychain(service: "dev.midorinome.ichime.shikimori")
    let credentials: Credentials?
    if !clientID.isEmpty, let stored = try? keychain.read(account: Self.keychainAccount) {
      credentials = try? JSONDecoder().decode(Credentials.self, from: stored)
    }
    else {
      credentials = nil
    }

    self.clientID = clientID.isEmpty ? nil : clientID
    self.keychain = keychain
    self.credentials = credentials
    self.account = AccountState(accountName: credentials?.accountName, publishAuthChange: publishAuthChange)
  }

  // MARK: Static Functions

  private static func randomValue() -> String {
    var generator = SystemRandomNumberGenerator()
    let bytes = (0..<32).map { _ in UInt8.random(in: .min ... .max, using: &generator) }
    return Self.base64URL(Data(bytes))
  }

  private static func base64URL(_ data: Data) -> String {
    data.base64EncodedString()
      .replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "=", with: "")
  }

  // MARK: Functions

  public func signIn(
    at baseURL: URL,
    authenticate: @Sendable (URL, String) async throws -> URL,
  ) async throws {
    guard let clientID = self.clientID, self.credentials == nil, self.signInAttempt == nil else { return }

    let attempt = UUID()
    self.signInAttempt = attempt
    defer {
      if self.signInAttempt == attempt { self.signInAttempt = nil }
    }

    let state = Self.randomValue()
    let verifier = Self.randomValue()
    let challenge = Self.base64URL(Data(SHA256.hash(data: Data(verifier.utf8))))
    let url = ShikimoriAuthorizationURL.make(
      baseURL: baseURL,
      clientID: clientID,
      redirectURI: Self.redirectURI,
      state: state,
      challenge: challenge,
    )
    let callback = try await authenticate(url, Self.redirectURI.scheme!)
    try Task.checkCancellation()
    guard self.signInAttempt == attempt else { throw CancellationError() }
    guard callback.scheme == Self.redirectURI.scheme, callback.host() == nil,
      callback.path == Self.redirectURI.path,
      let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems,
      items.filter({ $0.name == "state" }).map(\.value) == [state]
    else { throw SignInError.invalidCallback }

    let codes = items.filter { $0.name == "code" }
    guard codes.count == 1, let code = codes.first?.value, !code.isEmpty else { throw SignInError.invalidCallback }

    let tokens = try await self.requestTokens(
      baseURL: baseURL,
      .OAuthCodeGrant(
        .init(
          grantType: .authorizationCode,
          clientId: clientID,
          redirectUri: Self.redirectURI.absoluteString,
          code: code,
          codeVerifier: verifier,
        )
      ),
    )
    let accountName = try await self.loadAccountName(baseURL: baseURL, accessToken: tokens.accessToken)
    try Task.checkCancellation()
    guard self.signInAttempt == attempt else { throw CancellationError() }

    try await self.save(Credentials(accountName: accountName, tokens: tokens))
  }

  public func signOut() async throws {
    try await self.save(nil)
  }

  nonisolated public func accessTokenProvider(for baseURL: URL) -> ShikimoriGraphQLClient.AccessTokenProvider {
    { rejectedToken in
      do {
        return try await self.accessToken(for: baseURL, replacing: rejectedToken)
      }
      catch RequestError.invalidGrant {
        return nil
      }
    }
  }

  private func accessToken(for baseURL: URL, replacing rejectedToken: String?) async throws -> String? {
    guard let clientID = self.clientID, let credentials = self.credentials else { return nil }

    if let refresh = self.refresh { return try await refresh.task.value }
    if credentials.tokens.expiresAt > .now.addingTimeInterval(60), credentials.tokens.accessToken != rejectedToken {
      return credentials.tokens.accessToken
    }

    let id = UUID()
    let task = Task {
      defer {
        if self.refresh?.id == id { self.refresh = nil }
      }
      do {
        let tokens = try await self.requestTokens(
          baseURL: baseURL,
          .OAuthRefreshGrant(
            .init(
              grantType: .refreshToken,
              clientId: clientID,
              refreshToken: credentials.tokens.refreshToken,
            )
          ),
        )
        try Task.checkCancellation()
        try await self.save(Credentials(accountName: credentials.accountName, tokens: tokens))
        return tokens.accessToken
      }
      catch RequestError.invalidGrant {
        try Task.checkCancellation()
        try await self.signOut()
        throw RequestError.invalidGrant
      }
    }
    self.refresh = (id, task)
    return try await task.value
  }

  private func requestTokens(
    baseURL: URL,
    _ grant: Operations.RequestOAuthTokens.Input.Body.UrlEncodedFormPayload,
  ) async throws -> Tokens {
    let client = Client.shikimoriOAuth(baseURL: baseURL)
    let response: Components.Schemas.OAuthTokens
    switch try await client.requestOAuthTokens(
      headers: .init(userAgent: AppInfo.userAgent),
      body: .urlEncodedForm(grant),
    ) {
    case .ok(let result):
      response = try result.body.json
    case .badRequest(let result):
      if try result.body.json.error == "invalid_grant" {
        throw RequestError.invalidGrant
      }
      throw RequestError.httpStatus(400)
    case .undocumented(let code, _):
      throw RequestError.httpStatus(code)
    }

    guard !response.accessToken.isEmpty, !response.refreshToken.isEmpty, response.expiresIn > 0 else {
      throw RequestError.invalidResponse
    }

    return Tokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
      expiresAt: .now.addingTimeInterval(TimeInterval(response.expiresIn)),
    )
  }

  private func loadAccountName(baseURL: URL, accessToken: String) async throws -> String {
    let client = Client.shikimoriOAuth(baseURL: baseURL, accessToken: accessToken)
    switch try await client.getCurrentUser(headers: .init(userAgent: AppInfo.userAgent)) {
    case .ok(let result):
      return try result.body.json.nickname
    case .unauthorized:
      throw RequestError.httpStatus(401)
    case .undocumented(let code, _):
      throw RequestError.httpStatus(code)
    }
  }

  private func save(_ credentials: Credentials?) async throws {
    let previousAccountName = self.credentials?.accountName
    if let credentials {
      try self.keychain.save(JSONEncoder().encode(credentials), account: Self.keychainAccount)
    }
    else {
      try self.keychain.delete(account: Self.keychainAccount)
      self.signInAttempt = nil
      self.refresh?.task.cancel()
      self.refresh = nil
    }
    self.credentials = credentials
    guard previousAccountName != credentials?.accountName else { return }

    self.accountRevision += 1
    await self.account.updateAccountName(credentials?.accountName, revision: self.accountRevision)
  }
}
