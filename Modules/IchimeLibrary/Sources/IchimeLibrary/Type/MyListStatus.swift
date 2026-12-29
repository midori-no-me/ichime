import Anime365Kit

public enum MyListStatus: String, CaseIterable, Sendable {
  case watching
  case completed
  case onHold = "on_hold"
  case dropped
  case planned

  // MARK: Computed Properties

  public var websiteFilter: AnimeListWebsiteFilter {
    switch self {
    case .watching: .watching
    case .completed: .completed
    case .onHold: .onHold
    case .dropped: .dropped
    case .planned: .planned
    }
  }
}
