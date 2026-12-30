import Anime365Kit
import Foundation

struct Episode: Sendable {
  // MARK: Properties

  let seriesID: Int?
  let label: String?
  let title: String?

  // MARK: Lifecycle

  init(_ episode: Components.Schemas.EpisodeWithOptionalFields) {
    self.seriesID = episode.seriesId
    self.label = Self.nonEmpty(episode.episodeFull)
    self.title = Self.nonEmpty(episode.episodeTitle)
  }

  // MARK: Static Functions

  private static func nonEmpty(_ text: String?) -> String? {
    guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }

    return text
  }
}
