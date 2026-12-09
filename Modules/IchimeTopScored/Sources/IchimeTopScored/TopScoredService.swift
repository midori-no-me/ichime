import Foundation
import IchimeShow

@MainActor
public struct TopScoredService {
  // MARK: Nested Types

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

  public func loadPage(baseURL: URL, offset: Int = 0) async throws -> Page {
    // The series API ranks shows by score when order is omitted.
    let page = try await self.showService.list(
      baseURL: baseURL,
      offset: offset,
      limit: 12,
      fields: [.id, .fullTitle, .titles, .posterURL, .kind, .myAnimeListScore, .airingSeason],
    )

    return Page(shows: page.shows.compactMap(ShowPreview.init(show:)), nextOffset: page.nextOffset)
  }
}
