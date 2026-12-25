import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class PendingWatchedConfirmationRepository {
  // MARK: Nested Types

  public struct Entry: Codable, Equatable, Sendable {
    // MARK: Properties

    public let showTitle: String
    public let episodeLabel: String
    public let translationID: Int

    // MARK: Lifecycle

    public init(showTitle: String, episodeLabel: String, translationID: Int) {
      self.showTitle = showTitle
      self.episodeLabel = episodeLabel
      self.translationID = translationID
    }
  }

  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "pendingWatchedConfirmation")
  public var entry: Entry? = nil

  @ObservableOnly public private(set) var watchProgressRevision = UUID()

  // MARK: Lifecycle

  public convenience init(websiteID: String, userDefaults: UserDefaults = .standard) {
    self.init(userDefaults: userDefaults, prefix: "\(websiteID)_")
  }

  // MARK: Functions

  public func complete(_ entry: Entry) {
    if self.entry == entry {
      self.entry = nil
    }
    self.watchProgressRevision = UUID()
  }

  public func complete(translationID: Int) {
    if self.entry?.translationID == translationID {
      self.entry = nil
    }
    self.watchProgressRevision = UUID()
  }
}
