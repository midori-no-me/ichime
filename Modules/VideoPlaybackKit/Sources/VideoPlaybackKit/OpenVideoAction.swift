import SwiftUI

public struct OpenVideoAction {
  // MARK: Nested Types

  public struct Metadata {
    // MARK: Properties

    let title: String?
    let subtitle: String?
    let artworkURL: URL?
    let description: String?
    let genre: String?
    let contentRating: String?
    let releaseYear: Int?

    // MARK: Lifecycle

    public init(
      title: String? = nil,
      subtitle: String? = nil,
      artworkURL: URL? = nil,
      description: String? = nil,
      genre: String? = nil,
      contentRating: String? = nil,
      releaseYear: Int? = nil,
    ) {
      self.title = title
      self.subtitle = subtitle
      self.artworkURL = artworkURL
      self.description = description
      self.genre = genre
      self.contentRating = contentRating
      self.releaseYear = releaseYear
    }
  }

  public struct ProgressMilestone {
    // MARK: Properties

    let fraction: Double
    let action: @MainActor () async -> Void

    // MARK: Lifecycle

    public init(fraction: Double, action: @escaping @MainActor () async -> Void) {
      self.fraction = fraction
      self.action = action
    }
  }

  struct Subtitles {
    let url: URL
    let language: String?
  }

  // MARK: Properties

  let open:
    @MainActor (URL, Metadata, Subtitles?, ProgressMilestone?, Bool, @escaping @MainActor (Bool) -> Void) -> Void

  // MARK: Functions

  /// Calls `completion` with whether the player was presented.
  /// On tvOS, pass `showsSkipIntroButton: true` to add the skip button to the playback controls.
  @MainActor
  public func callAsFunction(
    _ url: URL,
    metadata: Metadata = .init(),
    subtitlesVTTURL: URL? = nil,
    subtitlesLanguage: String? = nil,
    progressMilestone: ProgressMilestone? = nil,
    showsSkipIntroButton: Bool = false,
    completion: @escaping @MainActor (Bool) -> Void = { _ in },
  ) {
    self.open(
      url,
      metadata,
      subtitlesVTTURL.map { Subtitles(url: $0, language: subtitlesLanguage) },
      progressMilestone,
      showsSkipIntroButton,
      completion,
    )
  }
}

extension EnvironmentValues {
  @Entry public internal(set) var openVideo = OpenVideoAction { _, _, _, _, _, completion in completion(false) }
}

extension KeyPath where Root == EnvironmentValues, Value == OpenVideoAction {
  public static var openVideo: KeyPath<EnvironmentValues, OpenVideoAction> { \.openVideo }
}
