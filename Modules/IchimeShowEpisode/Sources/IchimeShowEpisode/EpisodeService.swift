import Anime365Kit
import Foundation
import IchimeUtils

struct EpisodeService: Sendable {
  // MARK: Nested Types

  enum Field: String, CaseIterable, Sendable {
    case seriesID = "seriesId"
    case label = "episodeFull"
    case title = "episodeTitle"
  }

  private enum LookupError: LocalizedError {
    case notFound

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Эпизод не найден.") }
  }

  private struct UnexpectedAPIErrorCode: LocalizedError {
    // MARK: Properties

    let code: Int
    let message: String

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданную ошибку из API.") }
    var failureReason: String? { String(localized: "Ошибка \(self.code): \(self.message)") }
  }

  private struct UnexpectedStatusCode: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданный статус-код.") }
    var failureReason: String? { String(localized: "Статус-код \(self.code).") }
  }

  // MARK: Static Functions

  private static func requestedFields(_ fields: Set<Field>?) -> String? {
    guard let fields, !fields.isEmpty else { return nil }

    return Field.allCases.filter(fields.contains).map(\.rawValue).joined(separator: ",")
  }

  // MARK: Functions

  /// Omitting `fields` uses the server's default field selection.
  func get(id: Int, baseURL: URL, fields: Set<Field>? = nil) async throws -> Episode {
    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
    let response = try await client.getEpisode(
      path: .init(id: id),
      query: .init(fields: Self.requestedFields(fields)),
    )

    switch response {
    case .ok(let payload):
      switch try payload.body.json {
      case .GetEpisodeResponseBody(let body):
        return Episode(body.data)
      case .ErrorResponseBody(let body):
        throw body.error.code == 404
          ? LookupError.notFound : UnexpectedAPIErrorCode(code: body.error.code, message: body.error.message)
      }
    case .undocumented(let statusCode, _):
      throw UnexpectedStatusCode(code: statusCode)
    }
  }
}
