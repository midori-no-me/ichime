import Anime365APIClient
import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

enum IssueAccessTokenError: LocalizedError {
  case credentialsRejected
  case unexpectedSiteError(code: Int, message: String)
  case unexpectedSiteStatusCode(statusCode: Int)
  case unexpected(underlyingError: (any Error)? = nil)

  // MARK: Computed Properties

  var errorDescription: String? {
    switch self {
    case .credentialsRejected: String(localized: "Неверные почта или пароль.")
    case .unexpectedSiteError: String(localized: "Неизвестная ошибка сайта.")
    case .unexpectedSiteStatusCode: String(localized: "Неожиданный ответ от сайта.")
    case .unexpected: String(localized: "Неизвестная ошибка.")
    }
  }

  var failureReason: String? {
    switch self {
    case .unexpectedSiteError(let code, let message): String(localized: "Ошибка API \(code): \(message)")
    case .unexpectedSiteStatusCode(let statusCode): String(localized: "Статус-код \(statusCode)")
    case .unexpected(let underlyingError): authErrorDetails(underlyingError)
    default: nil
    }
  }
}

enum GetCurrentUserError: LocalizedError {
  case unexpectedSiteError(code: Int, message: String)
  case unexpectedSiteStatusCode(statusCode: Int)
  case unexpected(underlyingError: (any Error)? = nil)

  // MARK: Computed Properties

  var errorDescription: String? {
    switch self {
    case .unexpectedSiteError: String(localized: "Неизвестная ошибка сайта.")
    case .unexpectedSiteStatusCode: String(localized: "Неожиданный ответ от сайта.")
    case .unexpected: String(localized: "Неизвестная ошибка.")
    }
  }

  var failureReason: String? {
    switch self {
    case .unexpectedSiteError(let code, let message): String(localized: "Ошибка API \(code): \(message)")
    case .unexpectedSiteStatusCode(let statusCode): String(localized: "Статус-код \(statusCode)")
    case .unexpected(let underlyingError): authErrorDetails(underlyingError)
    }
  }
}

private func authErrorDetails(_ error: (any Error)?) -> String? {
  guard let error else { return nil }
  let cause = (error as? ClientError)?.underlyingError ?? error
  return cause.localizedDescription.replacingOccurrences(
    of: #"([?&](?:email|password|access_token)=)[^&#\s]*"#,
    with: "$1•••",
    options: [.regularExpression, .caseInsensitive],
  )
}

struct Anime365AuthAPI: Sendable {
  // MARK: Nested Types

  private struct SiteErrorResponse: Decodable {
    let error: Components.Schemas._Error
  }

  private final class RedirectDelegate: NSObject, URLSessionTaskDelegate {
    func urlSession(
      _ session: URLSession,
      task: URLSessionTask,
      willPerformHTTPRedirection response: HTTPURLResponse,
      newRequest request: URLRequest,
      completionHandler: @escaping @Sendable (URLRequest?) -> Void
    ) {
      completionHandler(nil)
    }
  }

  // MARK: Properties

  private let transport: URLSessionTransport
  private let appID: String

  // MARK: Lifecycle

  init() {
    let configuredAppID = Bundle.main.object(forInfoDictionaryKey: "Anime365AppID") as? String

    guard let appID = configuredAppID?.trimmingCharacters(in: .whitespacesAndNewlines), !appID.isEmpty else {
      fatalError("Missing Anime365AppID in Info.plist. Set TUIST_ANIME365_APP_ID in .env and run make gen.")
    }

    let configuration = URLSessionConfiguration.ephemeral
    configuration.httpShouldSetCookies = false
    configuration.httpCookieStorage = nil
    configuration.urlCache = nil
    configuration.requestCachePolicy = .reloadIgnoringLocalCacheData

    let session = URLSession(configuration: configuration, delegate: RedirectDelegate(), delegateQueue: nil)

    self.transport = URLSessionTransport(configuration: .init(session: session))
    self.appID = appID
  }

  // MARK: Static Functions

  private static func decodeSiteError(_ body: HTTPBody?) async -> Components.Schemas._Error? {
    guard let body, let data = try? await Data(collecting: body, upTo: 4096) else { return nil }
    return try? JSONDecoder().decode(SiteErrorResponse.self, from: data).error
  }

  // MARK: Functions

  func issueAccessToken(email: String, password: String, baseURL: URL) async throws(IssueAccessTokenError) -> String {
    let client = Client.anime365(baseURL: baseURL, transport: self.transport)

    do {
      switch try await client.login(query: .init(app: self.appID, email: email, password: password)) {
      case .ok(let response):
        switch try response.body.json {
        case .case1(let payload):
          let token = payload.data.accessToken
          guard !token.isEmpty else { throw IssueAccessTokenError.unexpected() }
          return token
        case .case2(let payload):
          throw IssueAccessTokenError.unexpectedSiteError(code: payload.error.code, message: payload.error.message)
        }

      case .undocumented(let statusCode, let payload):
        if let error = await Self.decodeSiteError(payload.body) {
          throw IssueAccessTokenError.unexpectedSiteError(code: error.code, message: error.message)
        }
        if statusCode == 403 {
          throw IssueAccessTokenError.credentialsRejected
        }
        throw IssueAccessTokenError.unexpectedSiteStatusCode(statusCode: statusCode)
      }
    }
    catch let error as IssueAccessTokenError {
      throw error
    }
    catch {
      throw .unexpected(underlyingError: error)
    }
  }

  func getCurrentUser(accessToken: String, baseURL: URL) async throws(GetCurrentUserError) -> CurrentUser? {
    let client = Client.anime365(baseURL: baseURL, transport: self.transport)

    do {
      switch try await client.getMe(query: .init(accessToken: accessToken)) {
      case .ok(let payload):
        guard let user = try payload.body.json.data else {
          throw GetCurrentUserError.unexpected()
        }

        guard user.isLogined else { return nil }
        return CurrentUser(
          id: user.id,
          name: user.name,
          isPremium: user.isPremium,
          premiumUntil: CurrentUser.parsePremiumUntil(user.premiumUntil),
        )

      case .undocumented(let statusCode, let payload):
        if let error = await Self.decodeSiteError(payload.body) {
          throw GetCurrentUserError.unexpectedSiteError(code: error.code, message: error.message)
        }
        throw GetCurrentUserError.unexpectedSiteStatusCode(statusCode: statusCode)
      }
    }
    catch let error as GetCurrentUserError {
      throw error
    }
    catch {
      throw .unexpected(underlyingError: error)
    }
  }
}
