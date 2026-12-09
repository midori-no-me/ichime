import Anime365Kit
import Foundation

@MainActor
public struct ShowService {
  // MARK: Nested Types

  public enum Field: String, CaseIterable, Sendable {
    case id
    case fullTitle = "title"
    case titles
    case posterURL = "posterUrl"
    case kind = "type"
    case myAnimeListScore
    case airingSeason = "season"
  }

  public struct Page: Sendable {
    public let shows: [Show]
    public let nextOffset: Int?
  }

  private struct UnexpectedStatus: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Неожиданный ответ от сайта.") }
    var failureReason: String? { String(localized: "Статус-код \(self.code).") }
  }

  // MARK: Lifecycle

  public init() {}

  // MARK: Functions

  /// Omitting `fields` uses the server's default field selection.
  public func list(
    baseURL: URL,
    offset: Int? = nil,
    limit: Int? = nil,
    fields: Set<Field>? = nil,
    chips: SeriesChips? = nil,
    isActive: Bool? = nil,
    isAiring: Bool? = nil,
  ) async throws -> Page {
    let requestedFields = Field.allCases.filter { fields?.contains($0) == true }.map(\.rawValue).joined(separator: ",")
    let client = Client.anime365(baseURL: baseURL)
    let response = try await client.listSeries(
      query: .init(
        limit: limit,
        offset: offset,
        fields: requestedFields.isEmpty ? nil : requestedFields,
        chips: try chips?.build(),
        isActive: isActive.map { $0 ? ._1 : ._0 },
        isAiring: isAiring.map { $0 ? ._1 : ._0 },
      )
    )

    switch response {
    case .ok(let payload):
      let items = try payload.body.json.data

      let shows = items.map { item in
        let titles = item.titles.map { Show.Titles(romaji: $0.romaji, english: $0.en, russian: $0.ru) }
        let score: Double? = item.myAnimeListScore.flatMap { $0 > 0 ? $0 : nil }

        return Show(
          id: item.id,
          fullTitle: item.title,
          titles: titles,
          posterURL: item.posterUrl,
          kind: item._type.map(ShowKind.init(anime365Type:)),
          myAnimeListScore: score,
          airingSeason: item.season.flatMap(AiringSeason.init(anime365SeasonLabel:)),
        )
      }

      let pageSize = limit ?? 50
      let nextOffset = items.count == pageSize ? (offset ?? 0) + items.count : nil
      return Page(shows: shows, nextOffset: nextOffset)
    case .undocumented(let statusCode, _):
      throw UnexpectedStatus(code: statusCode)
    }
  }
}
