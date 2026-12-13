import Foundation
import IchimeShow

public struct ShowDetails: Sendable {
  public let title: ShowTitle
  public let posterURL: URL?
  public let descriptions: [Show.Description]
  public let kind: ShowKind?
  public let myAnimeListScore: Double?
  public let airingSeason: AiringSeason?
  public let year: Int?
  public let episodesTotal: Int?
  public let episodesReleased: Double?
  public let isAiring: Bool
  public let links: [Show.Link]
  public let genres: [String]
  public let episodes: [Show.Episode]

  private struct MissingTitle: LocalizedError {
    var errorDescription: String? { String(localized: "В ответе Anime 365 API отсутствует название тайтла.") }
  }

  init(show: Show) throws {
    guard let title = show.title else { throw MissingTitle() }
    self.title = title
    self.posterURL = show.posterURL
    self.descriptions = show.descriptions
    self.kind = show.kind
    self.myAnimeListScore = show.myAnimeListScore
    self.airingSeason = show.airingSeason
    self.year = show.year
    self.episodesTotal = show.episodesTotal
    self.isAiring = show.isAiring ?? false
    self.links = show.links
    self.genres = show.genres
    self.episodes = show.episodes

    let episodeNumberLimit = show.episodesTotal.map(Double.init) ?? .infinity
    self.episodesReleased = show.episodes.lazy
      .map(\.number)
      .filter { $0 > 0 && $0 <= episodeNumberLimit }
      .max()
  }
}
