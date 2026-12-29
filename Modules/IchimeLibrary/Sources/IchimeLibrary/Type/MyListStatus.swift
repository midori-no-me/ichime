import Anime365Kit
import SwiftUI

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

  public var color: Color {
    switch self {
    case .watching: .green
    case .completed: .blue
    case .onHold: .yellow
    case .dropped: .red
    case .planned: .gray
    }
  }
}
