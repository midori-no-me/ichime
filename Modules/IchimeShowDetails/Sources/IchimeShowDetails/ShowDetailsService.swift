import Foundation
import IchimeShow

@MainActor
public struct ShowDetailsService {
  private let showService: ShowService

  public init(showService: ShowService) {
    self.showService = showService
  }

  public func load(id: Int, baseURL: URL) async throws -> ShowDetails {
    let show = try await self.showService.get(
      id: id,
      baseURL: baseURL,
      fields: [
        .fullTitle, .titles, .posterURL, .descriptions, .kind, .myAnimeListScore, .airingSeason, .year,
        .episodesTotal, .isAiring, .links, .genres, .episodes,
      ],
    )
    return try ShowDetails(show: show)
  }
}
