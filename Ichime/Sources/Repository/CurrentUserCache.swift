import Anime365APIClient
import Foundation
import ObservableDefaults

struct CurrentUser: Codable, Sendable {
  // MARK: Nested Types

  private enum CodingKeys: String, CodingKey {
    case id
    case name
    case isPremium
    case premiumUntil
  }

  // MARK: Properties

  let id: Int
  let name: String
  let isPremium: Bool?
  let premiumUntil: Date?

  // MARK: Lifecycle

  init(id: Int, name: String, isPremium: Bool?, premiumUntil: Date?) {
    self.id = id
    self.name = name
    self.isPremium = isPremium
    self.premiumUntil = premiumUntil
  }
}

@ObservableDefaults @MainActor final class CurrentUserCache {
  // MARK: Nested Types

  struct Entry: Codable {
    let tokenDigest: String
    let user: CurrentUser
  }

  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "anime365CurrentUser")
  var entry: Entry? = nil
}
