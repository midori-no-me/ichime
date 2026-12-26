import Foundation
import IchimeShow

public struct RecentEpisodeVideo: Identifiable, Hashable, Sendable {
  // MARK: Properties

  public let translation: EpisodeTranslation
  public let episodeLabel: String
  public let episodeTitle: String
  public let showTitle: ShowTitle
  public let posterURL: URL?
  public let smallPosterURL: URL?

  // MARK: Computed Properties

  public var id: Int { self.translation.id }
  public var episodeID: Int { self.translation.episodeID }
  public var showID: Int? { self.translation.seriesID }

  // MARK: Lifecycle

  init?(_ item: Translation) {
    guard let episodeID = item.episodeID, let episodeLabel = item.episodeLabel, let showTitle = item.showTitle,
      let translation = try? EpisodeTranslation(item, episodeID: episodeID)
    else { return nil }

    self.translation = translation
    self.episodeLabel = episodeLabel
    self.episodeTitle = item.episodeTitle ?? episodeLabel
    self.showTitle = showTitle
    self.posterURL = item.posterURL
    self.smallPosterURL = item.smallPosterURL
  }

  // MARK: Static Functions

  public static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.id == rhs.id
  }

  // MARK: Functions

  public func hash(into hasher: inout Hasher) {
    hasher.combine(self.id)
  }
}
