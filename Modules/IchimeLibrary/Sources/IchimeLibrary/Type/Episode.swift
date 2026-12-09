import Foundation
import IchimeShow

public struct Episode: Identifiable, Hashable, Sendable {
  // MARK: Properties

  public let id: Int
  public let showID: Int
  public let showTitle: ShowTitle
  public let posterURL: URL?
  public let label: String

  // MARK: Static Functions

  public static func == (lhs: Episode, rhs: Episode) -> Bool {
    lhs.id == rhs.id
  }

  // MARK: Functions

  public func hash(into hasher: inout Hasher) {
    hasher.combine(self.id)
  }
}
