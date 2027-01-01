import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class RecentSearchesRepository {
  // MARK: Nested Types

  public struct Entry: Codable, Sendable {
    public let query: String
    public let date: Date
  }

  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "recentSearches")
  public private(set) var entries: [Entry] = []

  // MARK: Lifecycle

  public convenience init(websiteID: String, userDefaults: UserDefaults = .standard) {
    self.init(userDefaults: userDefaults, prefix: "\(websiteID)_")
  }

  // MARK: Functions

  public func record(_ query: String) {
    guard !query.isEmpty else { return }

    self.entries = [Entry(query: query, date: .now)] + self.entries.filter { $0.query != query }
  }
}
