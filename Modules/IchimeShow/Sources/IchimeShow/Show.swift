import Foundation

public struct Show: Sendable {
  // MARK: Nested Types

  public struct Titles: Sendable {
    public let romaji: String?
    public let english: String?
    public let russian: String?
  }

  // MARK: Properties

  public let id: Int?
  public let fullTitle: String?
  public let titles: Titles?
  public let posterURL: URL?
  public let kind: ShowKind?
  public let myAnimeListScore: Double?
  public let airingSeason: AiringSeason?
}
