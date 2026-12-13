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

  public init(
    id: Int,
    title: ShowTitle,
    posterURL: URL?,
    kind: ShowKind?,
    myAnimeListScore: Double?,
    airingSeason: AiringSeason?,
  ) {
    self.id = id
    self.title = title
    self.posterURL = posterURL
    self.kind = kind
    self.myAnimeListScore = myAnimeListScore
    self.airingSeason = airingSeason
  }

  public init?(show: Show) {
    guard let id = show.id, let title = show.title else { return nil }

    self.init(
      id: id,
      title: title,
      posterURL: show.posterURL,
      kind: show.kind,
      myAnimeListScore: show.myAnimeListScore,
      airingSeason: show.airingSeason,
    )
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
