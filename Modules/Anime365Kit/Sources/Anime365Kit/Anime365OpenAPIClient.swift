import Foundation
import OpenAPIURLSession

extension Client {
  private final class RedirectDelegate: NSObject, URLSessionTaskDelegate {
    func urlSession(
      _ session: URLSession,
      task: URLSessionTask,
      willPerformHTTPRedirection response: HTTPURLResponse,
      newRequest request: URLRequest,
      completionHandler: @escaping @Sendable (URLRequest?) -> Void,
    ) {
      completionHandler(nil)
    }
  }

  private static let transportLock = NSLock()
  // Access is serialized by transportLock.
  nonisolated(unsafe) private static var transports: [String: URLSessionTransport] = [:]

  public static func anime365(baseURL: URL, userAgent: String) -> Self {
    Self(
      serverURL: baseURL.appendingPathComponent("api", isDirectory: false),
      transport: Self.anime365Transport(userAgent: userAgent),
    )
  }

  private static func anime365Transport(userAgent: String) -> URLSessionTransport {
    Self.transportLock.withLock {
      if let transport = Self.transports[userAgent] {
        return transport
      }

      let configuration = URLSessionConfiguration.ephemeral
      configuration.httpAdditionalHeaders = ["User-Agent": userAgent]
      configuration.httpShouldSetCookies = false
      configuration.httpCookieStorage = nil
      configuration.urlCache = nil
      configuration.requestCachePolicy = .reloadIgnoringLocalCacheData

      let session = URLSession(configuration: configuration, delegate: RedirectDelegate(), delegateQueue: nil)
      let transport = URLSessionTransport(configuration: .init(session: session))
      Self.transports[userAgent] = transport
      return transport
    }
  }
}
