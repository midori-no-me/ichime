import Anime365Kit
import Foundation
import IchimeLibrary
import IchimeSettings
import IchimeShow

@MainActor
public struct OngoingsService {
  // MARK: Nested Types

  public struct Page: Sendable {
    public let shows: [ShowPreview]
    public let nextOffset: Int?
  }

  private struct UnexpectedStatus: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Неожиданный ответ от сайта.") }
    var failureReason: String? { String(localized: "Статус-код \(self.code).") }
  }

  // MARK: Properties

  private let anime365BaseURLRepository: Anime365BaseURLRepository
  private let pageSize = 12

  // MARK: Lifecycle

  public init(anime365BaseURLRepository: Anime365BaseURLRepository) {
    self.anime365BaseURLRepository = anime365BaseURLRepository
  }

  // MARK: Functions

  public func loadPage(offset: Int = 0, currentSeason: AiringSeason = .current()) async throws -> Page {
    let startSeason = currentSeason.shifted(by: -4)
    let excludedTypes: [Components.Schemas.SeriesType] = [.music, .pv, .cm]

    var chips = SeriesChips()
    chips.add(.type, values: excludedTypes.map { .init($0.rawValue) }, matching: .exclude)
    chips.add(.yearSeason, .range(from: startSeason.anime365Name, through: currentSeason.anime365Name))

    let client = Client.anime365(baseURL: self.anime365BaseURLRepository.baseURL)
    let response = try await client.listSeries(
      query: .init(
        limit: self.pageSize,
        offset: offset,
        fields: ["id", "title", "titles", "posterUrl", "type", "myAnimeListScore", "season"].joined(separator: ","),
        chips: try chips.build(),
        isActive: ._1,
        isAiring: ._1,
      )
    )

    switch response {
    case .ok(let payload):
      let items = try payload.body.json.data

      let shows = items.compactMap { item -> ShowPreview? in
        guard let id = item.id, let fullTitle = item.title, let titles = item.titles else { return nil }

        let score = item.myAnimeListScore ?? 0

        return ShowPreview(
          id: id,
          title: ShowTitle(titles, fullTitle: fullTitle),
          posterURL: item.posterUrl,
          kind: item._type.map(ShowKind.init(anime365Type:)),
          myAnimeListScore: score > 0 ? score : nil,
          airingSeason: item.season.flatMap(AiringSeason.init(anime365SeasonLabel:)),
        )
      }

      return Page(shows: shows, nextOffset: items.count == self.pageSize ? offset + items.count : nil)
    case .undocumented(let statusCode, _):
      throw UnexpectedStatus(code: statusCode)
    }
  }
}
