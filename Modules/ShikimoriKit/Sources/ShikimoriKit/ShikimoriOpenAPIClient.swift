import Foundation
import HTTPTypes
import OpenAPIRuntime
import OpenAPIURLSession

extension Client {
  private struct BearerAuthorization: ClientMiddleware {
    // MARK: Properties

    let accessToken: String

    // MARK: Functions

    func intercept(
      _ request: HTTPRequest,
      body: HTTPBody?,
      baseURL: URL,
      operationID: String,
      next: @Sendable (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?),
    ) async throws -> (HTTPResponse, HTTPBody?) {
      var request = request
      request.headerFields[.authorization] = "Bearer \(self.accessToken)"
      return try await next(request, body, baseURL)
    }
  }

  private struct ShikimoriDateTranscoder: DateTranscoder {
    // MARK: Properties

    private let format = Date.ISO8601FormatStyle(includingFractionalSeconds: true)

    // MARK: Functions

    func encode(_ date: Date) throws -> String {
      self.format.format(date)
    }

    func decode(_ dateString: String) throws -> Date {
      try self.format.parse(dateString)
    }
  }

  private static let oauthTransport: URLSessionTransport = {
    let session = URLSession(configuration: .ephemeral, delegate: ShikimoriNoRedirects(), delegateQueue: nil)
    return URLSessionTransport(configuration: .init(session: session, httpBodyProcessingMode: .buffered))
  }()

  public static func shikimori(baseURL: URL) -> Self {
    Self(
      serverURL: baseURL,
      configuration: .init(dateTranscoder: ShikimoriDateTranscoder()),
      transport: URLSessionTransport(),
    )
  }

  public static func shikimoriOAuth(baseURL: URL, accessToken: String? = nil) -> Self {
    Self(
      serverURL: baseURL,
      transport: Self.oauthTransport,
      middlewares: accessToken.map { [BearerAuthorization(accessToken: $0)] } ?? [],
    )
  }
}

final class ShikimoriNoRedirects: NSObject, URLSessionTaskDelegate {
  func urlSession(
    _ session: URLSession,
    task: URLSessionTask,
    willPerformHTTPRedirection response: HTTPURLResponse,
    newRequest request: URLRequest,
  ) async -> URLRequest? {
    nil
  }
}
