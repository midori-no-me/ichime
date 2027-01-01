import Anime365Kit
import Foundation
import IchimeUtils

@MainActor
public struct ShowService {
  // MARK: Nested Types

  public enum Field: String, CaseIterable, Sendable {
    case id
    case descriptions
    case titles
    case posterURL = "posterUrl"
    case smallPosterURL = "posterUrlSmall"
    case kind = "type"
    case myAnimeListID = "myAnimeListId"
    case myAnimeListScore
    case airingSeason = "season"
    case year
    case episodesTotal = "numberOfEpisodes"
    case isAiring
    case links
    case genres
    case episodes
  }

  public struct Page: Sendable {
    public let shows: [Show]
    public let nextOffset: Int?
  }

  public enum LookupError: LocalizedError {
    case notFound

    // MARK: Computed Properties

    public var errorDescription: String? {
      switch self {
      case .notFound: String(localized: "Тайтл не найден.")
      }
    }
  }

  private struct UnexpectedStatusCode: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданный статус-код.") }
    var failureReason: String? { String(localized: "Статус-код \(self.code).") }
  }

  private struct UnexpectedAPIErrorCode: LocalizedError {
    // MARK: Properties

    let code: Int
    let message: String

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданную ошибку из API.") }
    var failureReason: String? { String(localized: "Ошибка \(self.code): \(self.message)") }
  }

  // MARK: Lifecycle

  public init() {}

  // MARK: Static Functions

  private static func requestedFields(_ fields: Set<Field>?) -> String? {
    guard let fields, !fields.isEmpty else { return nil }

    return Field.allCases.filter(fields.contains).map(\.rawValue).joined(separator: ",")
  }

  // MARK: Functions

  public func get(id: Int, baseURL: URL, fields: Set<Field>? = nil) async throws -> Show {
    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
    let response = try await client.getSeries(
      path: .init(id: id),
      query: .init(fields: Self.requestedFields(fields)),
    )

    switch response {
    case .ok(let payload):
      switch try payload.body.json {
      case .GetSeriesResponseBody(let body):
        return Show(body.data)
      case .ErrorResponseBody(let body):
        throw body.error.code == 404
          ? LookupError.notFound : UnexpectedAPIErrorCode(code: body.error.code, message: body.error.message)
      }
    case .undocumented(let statusCode, _):
      throw UnexpectedStatusCode(code: statusCode)
    }
  }

  /// Omitting `fields` uses the server's default field selection.
  public func list(
    baseURL: URL,
    offset: Int? = nil,
    limit: Int? = nil,
    fields: Set<Field>? = nil,
    query: String? = nil,
    chips: SeriesChips? = nil,
    myAnimeListIDs: [Int]? = nil,
    isActive: Bool? = nil,
    isAiring: Bool? = nil,
    year: Int? = nil,
  ) async throws -> Page {
    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
    let response = try await client.listSeries(
      query: .init(
        limit: limit,
        offset: offset,
        fields: Self.requestedFields(fields),
        query: query,
        chips: try chips?.build(),
        myAnimeListIds: myAnimeListIDs,
        isActive: isActive.map { $0 ? ._1 : ._0 },
        isAiring: isAiring.map { $0 ? ._1 : ._0 },
        year: year,
      )
    )

    switch response {
    case .ok(let payload):
      let items = try payload.body.json.data

      let pageSize = limit ?? 50
      let nextOffset = items.count == pageSize ? (offset ?? 0) + items.count : nil
      return Page(shows: items.map(Show.init), nextOffset: nextOffset)
    case .undocumented(let statusCode, _):
      throw UnexpectedStatusCode(code: statusCode)
    }
  }

  public func showsByMyAnimeListID(_ ids: [Int], baseURL: URL, fields: Set<Field>?) async throws -> [Int: Show] {
    guard !ids.isEmpty else { return [:] }

    let lookupFields = fields.flatMap { $0.isEmpty ? nil : $0.union([.myAnimeListID]) }
    var showsByID: [Int: Show] = [:]
    var offset: Int? = 0
    while let pageOffset = offset {
      let page = try await self.list(
        baseURL: baseURL,
        offset: pageOffset,
        limit: 100,
        fields: lookupFields,
        myAnimeListIDs: ids,
      )
      for show in page.shows {
        guard let id = show.myAnimeListID else { continue }

        if let existing = showsByID[id] {
          guard
            show.id != nil,
            existing.id == nil || (!existing.title.hasLocalizedTitle && show.title.hasLocalizedTitle)
          else { continue }
        }
        showsByID[id] = show
      }
      offset = page.nextOffset
    }
    return showsByID
  }
}
