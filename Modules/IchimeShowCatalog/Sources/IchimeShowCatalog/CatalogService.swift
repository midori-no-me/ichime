import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeUtils
import ShikimoriKit

@MainActor
public struct CatalogService {
  // MARK: Nested Types

  public enum Period: Hashable, Sendable {
    case season(AiringSeason)
    case year(Int)
  }

  public struct Page: Sendable {
    // MARK: Properties

    public let shows: [ShowPreview]
    public let nextOffset: Int?

    // MARK: Lifecycle

    fileprivate init(_ page: ShowService.Page) {
      self.init(shows: page.shows, nextOffset: page.nextOffset)
    }

    fileprivate init(shows: [Show], nextOffset: Int?) {
      self.shows = shows.compactMap(ShowPreview.init(show:))
      self.nextOffset = nextOffset
    }
  }

  private struct ShikimoriStatusError: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Shikimori вернул статус-код \(self.code).") }
  }

  // MARK: Static Properties

  private static let previewFields: Set<ShowService.Field> = [
    .id, .titles, .posterURL, .smallPosterURL, .kind, .myAnimeListScore, .airingSeason,
  ]

  // MARK: Properties

  private let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  private let shikimoriAuthService: ShikimoriAuthService
  private let showService: ShowService

  // MARK: Lifecycle

  public init(
    shikimoriBaseURLRepository: ShikimoriBaseURLRepository,
    shikimoriAuthService: ShikimoriAuthService,
    showService: ShowService,
  ) {
    self.shikimoriBaseURLRepository = shikimoriBaseURLRepository
    self.shikimoriAuthService = shikimoriAuthService
    self.showService = showService
  }

  // MARK: Functions

  public func search(query: String, baseURL: URL, offset: Int) async throws -> Page {
    let page = try await self.showService.list(
      baseURL: baseURL,
      offset: offset,
      limit: 24,
      fields: Self.previewFields,
      query: query,
    )
    return Page(page)
  }

  public func loadCalendar(baseURL: URL, shikimoriBaseURL: URL) async throws -> [CalendarEpisode] {
    let client = ShikimoriKit.Client.shikimori(baseURL: shikimoriBaseURL)
    let entries: [ShikimoriKit.Components.Schemas.CalendarEntry]
    switch try await client.getCalendar(headers: .init(userAgent: AppInfo.userAgent)) {
    case .ok(let response):
      entries = try response.body.json
    case .undocumented(let status, _):
      throw ShikimoriStatusError(code: status)
    }

    let cutoff = Date.now.addingTimeInterval(-CalendarEpisode.releaseGracePeriod)
    let upcoming = entries.compactMap { entry -> (myAnimeListID: Int, episode: Int, releaseDate: Date)? in
      guard let episode = entry.nextEpisode, let releaseDate = entry.nextEpisodeAt, releaseDate >= cutoff else {
        return nil
      }

      return (entry.anime.id, episode, releaseDate)
    }
    let ids = Set(upcoming.map(\.myAnimeListID)).sorted()

    let showsByID = try await self.showService.showsByMyAnimeListID(
      ids,
      baseURL: baseURL,
      fields: [.id, .titles, .posterURL, .smallPosterURL],
    )

    return upcoming.compactMap { entry in
      guard let show = showsByID[entry.myAnimeListID].flatMap(ShowPreview.init(show:)) else { return nil }

      return CalendarEpisode(show: show, episode: entry.episode, releaseDate: entry.releaseDate)
    }
  }

  public func loadOngoings(
    baseURL: URL,
    offset: Int = 0,
    currentSeason: AiringSeason = .current(),
  ) async throws -> Page {
    let startSeason = currentSeason.shifted(by: -4)
    let excludedTypes: [Anime365Kit.Components.Schemas.SeriesType] = [.music, .pv, .cm]

    var chips = SeriesChips()
    chips.add(.type, values: excludedTypes.map { .init($0.rawValue) }, matching: .exclude)
    chips.add(.yearSeason, .range(from: startSeason.anime365Name, through: currentSeason.anime365Name))

    let page = try await self.showService.list(
      baseURL: baseURL,
      offset: offset,
      limit: 12,
      fields: Self.previewFields,
      chips: chips,
      isActive: true,
      isAiring: true,
    )
    return Page(page)
  }

  public func loadSeasonal(baseURL: URL, period: Period, offset: Int = 0) async throws -> Page {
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
      fields: Self.previewFields,
      chips: chips,
      year: year,
    )
    return Page(page)
  }

  public func loadTopScored(baseURL: URL, offset: Int = 0) async throws -> Page {
    // The series API ranks shows by score when order is omitted.
    let page = try await self.showService.list(baseURL: baseURL, offset: offset, limit: 12, fields: Self.previewFields)
    return Page(page)
  }

  public func loadStudioShows(studioID: Int, baseURL: URL, offset: Int = 0) async throws -> Page {
    var chips = SeriesChips()
    chips.add(.studio, .init(studioID))

    let page = try await self.showService.list(
      baseURL: baseURL,
      offset: offset,
      limit: 24,
      fields: Self.previewFields,
      chips: chips,
    )
    return Page(page)
  }

  public func loadMostPopular(website: Website, baseURL: URL, offset: Int = 0) async throws -> Page {
    try await self.loadShikimoriPage(website: website, baseURL: baseURL, offset: offset)
  }

  public func loadUpcomingSeason(baseURL: URL, season: AiringSeason, offset: Int = 0) async throws -> Page {
    try await self.loadShikimoriPage(website: .anime365, baseURL: baseURL, season: season, offset: offset)
  }

  public func loadMostAnticipated(website: Website, baseURL: URL, offset: Int = 0) async throws -> Page {
    try await self.loadShikimoriPage(website: website, baseURL: baseURL, status: "anons", offset: offset)
  }

  public func loadRandom(baseURL: URL, offset: Int = 0) async throws -> Page {
    try await self.loadShikimoriPage(website: .hentai365, baseURL: baseURL, order: .random, offset: offset)
  }

  private func loadShikimoriPage(
    website: Website,
    baseURL: URL,
    order: ShikimoriGraphQLClient.OrderEnum = .popularity,
    status: String? = nil,
    season: AiringSeason? = nil,
    offset: Int = 0,
  ) async throws -> Page {
    let shikimoriBaseURL = self.shikimoriBaseURLRepository.baseURL
    let hentaiOnly = website == .hentai365
    let client = ShikimoriGraphQLClient(
      baseURL: shikimoriBaseURL,
      userAgent: AppInfo.userAgent,
      accessTokenProvider: self.shikimoriAuthService.accessTokenProvider(for: shikimoriBaseURL),
    )
    let limit = 24
    let offset = max(offset, 0)
    let seasonFilter = season.map { season in
      switch season.season {
      case .winter: "winter_\(season.year)"
      case .spring: "spring_\(season.year)"
      case .summer: "summer_\(season.year)"
      case .autumn: "fall_\(season.year)"
      }
    }
    let ids = try await client.animeIDs(
      rating: hentaiOnly ? "rx" : "!rx",
      censored: !hentaiOnly,
      order: order,
      page: offset / limit + 1,
      limit: limit,
      season: seasonFilter,
      status: status,
    )
    var showsByID = try await self.showService.showsByMyAnimeListID(ids, baseURL: baseURL, fields: Self.previewFields)
    let nextOffset = ids.count == limit ? offset + limit : nil
    return Page(shows: ids.compactMap { showsByID.removeValue(forKey: $0) }, nextOffset: nextOffset)
  }
}
