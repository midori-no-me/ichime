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

  init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.id = try container.decode(Int.self, forKey: .id)
    self.name = try container.decode(String.self, forKey: .name)
    self.isPremium = try container.decodeIfPresent(Bool.self, forKey: .isPremium)

    if let legacyValue = try? container.decode(String.self, forKey: .premiumUntil) {
      self.premiumUntil = Self.parsePremiumUntil(legacyValue)
    }
    else {
      self.premiumUntil = try container.decodeIfPresent(Date.self, forKey: .premiumUntil)
    }
  }

  // MARK: Static Functions

  static func parsePremiumUntil(_ value: String) -> Date? {
    let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !value.isEmpty else { return nil }
    if let date = try? Date.ISO8601FormatStyle().parse(value) {
      return date
    }

    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = .gmt
    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    if let date = formatter.date(from: value) {
      return date
    }
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.date(from: value)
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
