import Foundation
import IchimeSettings
import IchimeShow
import OrderedCollections

public struct EpisodeTranslationMetadata: Sendable {
  // MARK: Properties

  public let episodeLabel: String?
  public let posterURL: URL?
  public let description: String?
  public let genres: [String]
  public let year: Int?

  private let episodeTitle: String?
  private let localizedShowTitle: ShowTitle?

  // MARK: Lifecycle

  init?(episode: Episode?, show: Show?) {
    guard episode != nil || show != nil else { return nil }

    self.episodeLabel = episode?.label
    self.episodeTitle = episode?.title
    self.localizedShowTitle = show?.title
    self.posterURL = show?.posterURL ?? show?.smallPosterURL
    self.description = show?.descriptions.lazy.map(\.continuousText).first { !$0.isEmpty }
    self.genres = show?.genres ?? []
    self.year = show?.year
  }

  // MARK: Functions

  public func episodeSubtitle(fallbackLabel: String) -> String {
    let label = self.episodeLabel ?? fallbackLabel
    guard let episodeTitle = self.episodeTitle, episodeTitle != label else { return label }

    return "\(label) • \(episodeTitle)"
  }

  public func preferredShowTitle(using order: OrderedSet<PreferredTitleLanguage>) -> String? {
    self.localizedShowTitle?.orderedTitles(using: order).values.first
  }
}
