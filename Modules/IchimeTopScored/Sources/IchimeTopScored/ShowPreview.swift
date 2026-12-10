import Foundation
import IchimeShow

public struct ShowPreview: Identifiable, Hashable, Sendable {
  // MARK: Properties

  public let id: Int
  public let title: ShowTitle
  public let posterURL: URL?
  public let kind: ShowKind?
  public let myAnimeListScore: Double?
  public let airingSeason: AiringSeason?

  // MARK: Lifecycle

  init?(show: Show) {
    guard let id = show.id, let title = show.title else { return nil }

    self.id = id
    self.title = title
    self.posterURL = show.posterURL
    self.kind = show.kind
    self.myAnimeListScore = show.myAnimeListScore
    self.airingSeason = show.airingSeason
  }

  // MARK: Static Functions

  public static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.id == rhs.id
  }

  // MARK: Functions

  public func hash(into hasher: inout Hasher) {
    hasher.combine(self.id)
  }
}
