import Anime365APIClient
import Foundation
import OpenAPIURLSession

extension Client {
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

  private static let anime365Transport: URLSessionTransport = {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.httpShouldSetCookies = false
    configuration.httpCookieStorage = nil
    configuration.urlCache = nil
    configuration.requestCachePolicy = .reloadIgnoringLocalCacheData

    let session = URLSession(configuration: configuration, delegate: RedirectDelegate(), delegateQueue: nil)
    return URLSessionTransport(configuration: .init(session: session))
  }()

  static func anime365(baseURL: URL) -> Self {
    Self.anime365(baseURL: baseURL, transport: Self.anime365Transport)
  }
}
