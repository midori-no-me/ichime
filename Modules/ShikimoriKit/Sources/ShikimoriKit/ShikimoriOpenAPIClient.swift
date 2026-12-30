import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

extension Client {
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

  public static func shikimori(baseURL: URL) -> Self {
    Self(
      serverURL: baseURL,
      configuration: .init(dateTranscoder: ShikimoriDateTranscoder()),
      transport: URLSessionTransport(),
    )
  }
}
