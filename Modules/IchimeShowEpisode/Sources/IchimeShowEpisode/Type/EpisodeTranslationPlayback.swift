import Anime365Kit
import Foundation

public struct EpisodeTranslationPlayback: Sendable {
  // MARK: Nested Types

  public struct Quality: Hashable, Identifiable, Sendable {
    // MARK: Properties

    public let height: Int
    public let videoURL: URL

    // MARK: Computed Properties

    public var id: Self { self }
  }

  // MARK: Properties

  public let qualities: [Quality]
  public let subtitlesURL: URL?
  public let subtitlesVTTURL: URL?

  // MARK: Lifecycle

  init(_ embed: Components.Schemas.TranslationEmbed, baseURL: URL) {
    var seen: Set<Quality> = []
    self.qualities = embed.stream.compactMap { stream in
      guard stream.height > 0, let url = stream.urls.first else { return nil }

      let quality = Quality(height: stream.height, videoURL: url)
      return seen.insert(quality).inserted ? quality : nil
    }.sorted { $0.height > $1.height }
    self.subtitlesURL = embed.subtitlesUrl.flatMap { URL(string: $0, relativeTo: baseURL) }
    self.subtitlesVTTURL = embed.subtitlesVttUrl
  }
}
