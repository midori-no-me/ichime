import Anime365Kit
import Foundation
import IchimeShow

@MainActor
public struct ShowSeasonalService {
  // MARK: Nested Types

  public enum Period: Hashable, Sendable {
    case season(AiringSeason)
    case year(Int)
  }

  public struct Page: Sendable {
    public let shows: [ShowPreview]
    public let nextOffset: Int?
  }

  // MARK: Properties

  private let showService: ShowService

  // MARK: Lifecycle

  public init(showService: ShowService) {
    self.showService = showService
  }

  // MARK: Functions

  public func loadPage(baseURL: URL, period: Period, offset: Int = 0) async throws -> Page {
    let chips: SeriesChips?
    let year: Int?

    switch period {
    case .season(let season):
      var seasonChips = SeriesChips()
      seasonChips.add(.yearSeason, .init(season.anime365Name))
      chips = seasonChips
      year = nil
    case .year(let releaseYear):
      chips = nil
      year = releaseYear
    }

    let page = try await self.showService.list(
      baseURL: baseURL,
      offset: offset,
      limit: 12,
      fields: [.id, .fullTitle, .titles, .posterURL, .kind, .myAnimeListScore, .airingSeason],
      chips: chips,
      year: year,
    )

    return Page(shows: page.shows.compactMap(ShowPreview.init(show:)), nextOffset: page.nextOffset)
  }
}
