import Anime365Kit
import Foundation
import IchimeSettings

public struct EpisodeTranslationService {
  // MARK: Nested Types

  private struct UnexpectedStatusCode: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданный статус-код.") }
    var failureReason: String? { String(localized: "Статус-код \(self.code).") }
  }

  // MARK: Lifecycle

  public init() {}

  // MARK: Functions

  public func list(
    episodeID: Int,
    baseURL: URL,
    activeTypes: [EpisodeTranslationType],
  ) async throws -> [EpisodeTranslation] {
    let types =
      activeTypes.isEmpty || activeTypes.contains(.other)
      ? nil
      : EpisodeTranslation.Kind.knownAPITypes
        .filter { activeTypes.contains($0.value.preference) }
        .keys.sorted()
    let client = Client.anime365(baseURL: baseURL)
    let pageSize = 100
    let fields = ["id", "type", "authorsSummary", "height", "qualityType", "priority"]
    var translations: [EpisodeTranslation] = []
    var seenIDs: Set<Int> = []
    var offset = 0

    while true {
      try Task.checkCancellation()

      let response = try await client.listTranslations(
        query: .init(
          episodeId: episodeID,
          types: types,
          limit: pageSize,
          offset: offset,
          fields: fields.joined(separator: ","),
        ),
      )
      let page: [Components.Schemas.TranslationWithOptionalFields]
      switch response {
      case .ok(let payload):
        page = try payload.body.json.data
      case .undocumented(let statusCode, _):
        throw UnexpectedStatusCode(code: statusCode)
      }

      let pageTranslations = try page.map(EpisodeTranslation.init)
      translations.append(contentsOf: pageTranslations.filter { seenIDs.insert($0.id).inserted })

      guard page.count == pageSize else { break }
      offset += page.count
    }

    return translations.sorted { $0.priority > $1.priority }
  }
}
