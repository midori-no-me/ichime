import CryptoKit
import Foundation
import Observation

@Observable @MainActor public final class AuthSession {
  // MARK: Nested Types

  public enum State {
    case signedOut
    case signingIn
    case signedIn(CurrentUser)
  }

  public typealias PublishAuthChange = @MainActor (_ update: @MainActor () -> Void) -> Void

  private final class APICredentials {
    // MARK: Properties

    let accessToken: String
    let digest: String

    // MARK: Lifecycle

    init(accessToken: String) {
      self.accessToken = accessToken
      self.digest = Data(SHA256.hash(data: Data(accessToken.utf8))).base64EncodedString()
    }
  }

  // MARK: Properties

  public private(set) var state: State = .signedOut
  public private(set) var sessionID = UUID()

  private let accessTokenKeychainRepository = AccessTokenKeychainRepository()
  private let currentUserCache = CurrentUserCache()
  private let api = Anime365AuthAPI()
  private let publishAuthChange: PublishAuthChange
  private var apiCredentials: APICredentials?
  private var signInAttemptID: UUID?

  // MARK: Computed Properties

  public var currentUser: CurrentUser? {
    guard case .signedIn(let user) = self.state else { return nil }

    return user
  }

  public var accessToken: String? {
    guard case .signedIn = self.state else { return nil }

    return self.apiCredentials?.accessToken
  }

  public var isSigningIn: Bool { self.signInAttemptID != nil }

  // MARK: Lifecycle

  public init(publishAuthChange: @escaping PublishAuthChange = { update in update() }) {
    self.publishAuthChange = publishAuthChange

    self.restore()
  }

  // MARK: Functions

  public func signIn(baseURL: URL, email: String, password: String) async throws {
    guard !self.isSigningIn else { return }

    let attemptID = UUID()
    self.publishAuthChange {
      self.signInAttemptID = attemptID
      if case .signedOut = self.state {
        self.state = .signingIn
      }
    }

    defer {
      if self.signInAttemptID == attemptID {
        self.publishAuthChange {
          self.signInAttemptID = nil
          if case .signingIn = self.state {
            self.state = .signedOut
          }
        }
      }
    }

    let accessToken = try await self.api.issueAccessToken(
      baseURL: baseURL,
      email: email,
      password: password,
    )

    let apiCredentials: APICredentials = .init(accessToken: accessToken)

    let currentUser = try await self.api.getCurrentUser(baseURL: baseURL, accessToken: accessToken)

    guard self.signInAttemptID == attemptID else { return }

    try self.accessTokenKeychainRepository.save(accessToken)
    self.apiCredentials = apiCredentials
    self.currentUserCache.update(entry: .init(user: currentUser, tokenDigest: apiCredentials.digest))

    self.publishAuthChange {
      self.state = .signedIn(currentUser)
      self.sessionID = UUID()
    }
  }

  public func refresh(baseURL: URL) async throws {
    guard let credentials = self.apiCredentials, !self.isSigningIn else { return }

    let currentUser: CurrentUser?
    do {
      currentUser = try await self.api.getCurrentUser(
        baseURL: baseURL,
        accessToken: credentials.accessToken,
      )
    }
    catch .identifiedAsGuest {
      guard self.apiCredentials === credentials, !self.isSigningIn else { return }

      self.signOut()
      return
    }

    guard self.apiCredentials === credentials, !self.isSigningIn else { return }
    guard let currentUser else {
      self.signOut()
      return
    }

    self.currentUserCache.update(entry: .init(user: currentUser, tokenDigest: credentials.digest))

    self.publishAuthChange {
      self.state = .signedIn(currentUser)
    }
  }

  public func signOut() {
    self.publishAuthChange {
      self.state = .signedOut
      self.sessionID = UUID()
      self.signInAttemptID = nil
    }

    self.currentUserCache.delete()
    try? self.accessTokenKeychainRepository.delete()
    self.apiCredentials = nil
  }

  private func restore() {
    guard let accessToken = try? self.accessTokenKeychainRepository.read(),
      let entry = self.currentUserCache.get()
    else {
      return
    }

    let credentials = APICredentials(accessToken: accessToken)
    guard entry.tokenDigest == credentials.digest else { return }

    self.apiCredentials = credentials
    self.state = .signedIn(entry.user)
  }
}
