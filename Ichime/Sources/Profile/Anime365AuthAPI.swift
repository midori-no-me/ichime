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
    case .unexpectedSiteError: String(localized: "Неожиданный ответ от сайта.")
    case .unexpectedSiteStatusCode: String(localized: "Неожиданный ответ от сайта.")
    case .unexpected: String(localized: "Неизвестная ошибка.")
    }
  }

  var failureReason: String? {
    switch self {
    case .unexpectedSiteError(let code, let message): String(localized: "Ошибка API \(code): \(message)")
    case .unexpectedSiteStatusCode(let statusCode): String(localized: "Статус-код \(statusCode).")
    case .unexpected(let underlyingError): underlyingError?.localizedDescription
    default: nil
    }
  }
}

enum GetCurrentUserError: LocalizedError {
  case identifiedAsGuest
  case unexpectedSiteError(code: Int, message: String)
  case unexpectedSiteStatusCode(statusCode: Int)
  case unexpected(underlyingError: (any Error)? = nil)

  // MARK: Computed Properties

  var errorDescription: String? {
    switch self {
    case .identifiedAsGuest: String(localized: "Ошибка получения информации о пользователе.")
    case .unexpectedSiteError: String(localized: "Неожиданный ответ от сайта.")
    case .unexpectedSiteStatusCode: String(localized: "Неожиданный ответ от сайта.")
    case .unexpected: String(localized: "Неизвестная ошибка.")
    }
  }

  var failureReason: String? {
    switch self {
    case .identifiedAsGuest: String(localized: "Несмотря на успешную аутентификацию, сайт идентифицирует пользователя как гостя.")
    case .unexpectedSiteError(let code, let message): String(localized: "Ошибка API \(code): \(message)")
    case .unexpectedSiteStatusCode(let statusCode): String(localized: "Статус-код \(statusCode).")
    case .unexpected(let underlyingError): underlyingError?.localizedDescription
    }
  }
}

struct Anime365AuthAPI: Sendable {
  // MARK: Nested Types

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

  // MARK: Functions

  func issueAccessToken(baseURL: URL, email: String, password: String) async throws(IssueAccessTokenError) -> String {
    let client = Client.anime365(baseURL: baseURL, transport: self.transport)

    do {
      switch try await client.login(query: .init(app: self.appID, email: email, password: password)) {
      case .ok(let response):
        switch try response.body.json {
        case .AccessTokenCredentialsResponseBody(let payload):
          let token = payload.data.accessToken

          return token

        case .ErrorResponseBody(let payload):
          if payload.error.code == 403 {
            throw IssueAccessTokenError.credentialsRejected
          }

          throw IssueAccessTokenError.unexpectedSiteError(code: payload.error.code, message: payload.error.message)
        }

      case .undocumented(let statusCode, _):
        throw IssueAccessTokenError.unexpectedSiteStatusCode(statusCode: statusCode)
      }
    }
    catch let error as IssueAccessTokenError {
      throw error
    }
    catch {
      throw .unexpected(underlyingError: (error as? ClientError)?.underlyingError ?? error)
    }
  }

  func getCurrentUser(baseURL: URL, accessToken: String) async throws(GetCurrentUserError) -> CurrentUser {
    let client = Client.anime365(baseURL: baseURL, transport: self.transport)

    do {
      switch try await client.getMe(query: .init(accessToken: accessToken)) {
      case .ok(let payload):
        let user = try payload.body.json.data

        guard user.isLogined else {
          throw GetCurrentUserError.identifiedAsGuest
        }

        return CurrentUser(
          id: user.id,
          name: user.name.trimmingCharacters(in: .whitespacesAndNewlines),
          isPremium: user.isPremium,
          premiumUntil: ApiDateDecoder.decode(user.premiumUntil),
        )

      case .undocumented(let statusCode, _):
        throw GetCurrentUserError.unexpectedSiteStatusCode(statusCode: statusCode)
      }
    }
    catch let error as GetCurrentUserError {
      throw error
    }
    catch {
      throw .unexpected(underlyingError: (error as? ClientError)?.underlyingError ?? error)
    }
  }
}
