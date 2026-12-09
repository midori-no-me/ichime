import Anime365Kit
import IchimeSettings
import IchimeShow

@MainActor
public struct OngoingsService {
  // MARK: Nested Types

  public struct Page: Sendable {
    public let shows: [ShowPreview]
    public let nextOffset: Int?
  }

  // MARK: Properties

  private let anime365BaseURLRepository: Anime365BaseURLRepository
  private let showService: ShowService

  // MARK: Lifecycle

  public init(anime365BaseURLRepository: Anime365BaseURLRepository, showService: ShowService) {
    self.anime365BaseURLRepository = anime365BaseURLRepository
    self.showService = showService
  }

  // MARK: Functions

  public func loadPage(offset: Int = 0, currentSeason: AiringSeason = .current()) async throws -> Page {
    let startSeason = currentSeason.shifted(by: -4)
    let excludedTypes: [Components.Schemas.SeriesType] = [.music, .pv, .cm]

    var chips = SeriesChips()
    chips.add(.type, values: excludedTypes.map { .init($0.rawValue) }, matching: .exclude)
    chips.add(.yearSeason, .range(from: startSeason.anime365Name, through: currentSeason.anime365Name))

    let page = try await self.showService.list(
      baseURL: self.anime365BaseURLRepository.baseURL,
      offset: offset,
      limit: 12,
      fields: [.id, .fullTitle, .titles, .posterURL, .kind, .myAnimeListScore, .airingSeason],
      chips: chips,
      isActive: true,
      isAiring: true,
    )

    let previews = page.shows.compactMap { show -> ShowPreview? in
      guard let id = show.id, let fullTitle = show.fullTitle, let titles = show.titles else { return nil }

      return ShowPreview(
        id: id,
        title: ShowTitle(romaji: titles.romaji, english: titles.english, russian: titles.russian, fullTitle: fullTitle),
        posterURL: show.posterURL,
        kind: show.kind,
        myAnimeListScore: show.myAnimeListScore,
        airingSeason: show.airingSeason,
      )
    }

    return Page(shows: previews, nextOffset: page.nextOffset)
  }
}
