import Foundation
import IchimeSettings
import IchimeShow
import ShikimoriKit

@MainActor
public struct ShowDetailsService {
  // MARK: Properties

  private let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  private let showService: ShowService

  // MARK: Lifecycle

  public init(shikimoriBaseURLRepository: ShikimoriBaseURLRepository, showService: ShowService) {
    self.shikimoriBaseURLRepository = shikimoriBaseURLRepository
    self.showService = showService
  }

  // MARK: Functions

  public func load(id: Int, baseURL: URL) async throws -> ShowDetails {
    let show = try await self.showService.get(
      id: id,
      baseURL: baseURL,
      fields: [
        .titles, .posterURL, .smallPosterURL, .descriptions, .kind, .myAnimeListScore, .airingSeason, .year,
        .episodesTotal, .isAiring, .links, .genres, .episodes, .myAnimeListID,
      ],
    )

    var metadata: ShikimoriClient.AnimeMetadata?
    if let myAnimeListID = show.myAnimeListID, myAnimeListID > 0 {
      let client = ShikimoriClient(baseURL: self.shikimoriBaseURLRepository.baseURL)
      metadata = try? await client.animeMetadata(myAnimeListID: myAnimeListID)
      try Task.checkCancellation()
    }

    return ShowDetails(show: show, metadata: metadata)
  }
}
