import Foundation

public enum AnimeListWebsiteFilter: String, Sendable {
  case watching
  case completed
  case onHold = "onhold"
  case dropped
  case planned
}

public func animeListWebsiteURL(baseURL: URL, userID: Int, filter: AnimeListWebsiteFilter? = nil) -> URL {
  let listURL =
    baseURL
    .appendingPathComponent("users", isDirectory: true)
    .appendingPathComponent(String(userID), isDirectory: true)
    .appendingPathComponent("list", isDirectory: filter != nil)

  return filter.map { listURL.appendingPathComponent($0.rawValue, isDirectory: false) } ?? listURL
}
