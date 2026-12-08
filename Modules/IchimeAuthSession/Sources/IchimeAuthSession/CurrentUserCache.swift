import Foundation
import ObservableDefaults

public struct CurrentUser: Codable, Sendable {
  // MARK: Properties

  public let id: Int
  public let name: String
  public let isPremium: Bool
  public let premiumUntil: Date?

  // MARK: Lifecycle

  init(id: Int, name: String, isPremium: Bool, premiumUntil: Date?) {
    self.id = id
    self.name = name
    self.isPremium = isPremium
    self.premiumUntil = premiumUntil
  }
}

@ObservableDefaults @MainActor final class CurrentUserCache {
  // MARK: Nested Types

  struct Entry: Codable {
    let user: CurrentUser
    let tokenDigest: String
  }

  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "currentUser")
  private var entry: Entry? = nil

  // MARK: Functions

  func get() -> Entry? {
    self.entry
  }

  func update(entry: Entry) {
    self.entry = entry
  }

  func delete() {
    self.entry = nil
  }
}
