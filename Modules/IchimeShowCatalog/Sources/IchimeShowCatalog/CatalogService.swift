import Anime365Kit
import Foundation
import IchimeCore
import IchimeSettings
import IchimeShow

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
      self.shows = page.shows.compactMap(ShowPreview.init(show:))
      self.nextOffset = page.nextOffset
    }
  }

  // MARK: Static Properties

  private static let previewFields: Set<ShowService.Field> = [
    .id, .titles, .posterURL, .smallPosterURL, .kind, .myAnimeListScore, .airingSeason,
  ]

  // MARK: Properties

  private let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  private let showService: ShowService

  // MARK: Lifecycle

  public init(shikimoriBaseURLRepository: ShikimoriBaseURLRepository, showService: ShowService) {
    self.shikimoriBaseURLRepository = shikimoriBaseURLRepository
    self.showService = showService
  }

  // MARK: Functions

  public func loadOngoings(
    baseURL: URL,
    offset: Int = 0,
    currentSeason: AiringSeason = .current(),
  ) async throws -> Page {
    let startSeason = currentSeason.shifted(by: -4)
    let excludedTypes: [Components.Schemas.SeriesType] = [.music, .pv, .cm]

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
    try await self.loadShikimoriPage(website: website, baseURL: baseURL, status: .announced, offset: offset)
  }

  public func loadRandom(baseURL: URL, offset: Int = 0) async throws -> Page {
    try await self.loadShikimoriPage(website: .hentai365, baseURL: baseURL, order: .random, offset: offset)
  }

  private func loadShikimoriPage(
    website: Website,
    baseURL: URL,
    order: ShowService.ShikimoriOrder = .popularity,
    status: ShowService.ShikimoriStatus? = nil,
    season: AiringSeason? = nil,
    offset: Int = 0,
  ) async throws -> Page {
    let page = try await self.showService.list(
      baseURL: baseURL,
      shikimoriBaseURL: self.shikimoriBaseURLRepository.baseURL,
      hentaiOnly: website == .hentai365,
      order: order,
      status: status,
      season: season,
      offset: offset,
      fields: Self.previewFields,
    )
    return Page(page)
  }
}
