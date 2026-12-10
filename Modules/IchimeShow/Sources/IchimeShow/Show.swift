import Anime365Kit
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
  public let descriptions: [String]?
  public let posterURL: URL?
  public let kind: ShowKind?
  public let myAnimeListScore: Double?
  public let airingSeason: AiringSeason?

  // MARK: Lifecycle

  init(_ item: Components.Schemas.SeriesWithOptionalFields) {
    self.id = item.id
    self.fullTitle = item.title
    self.titles = item.titles.map { Titles(romaji: $0.romaji, english: $0.en, russian: $0.ru) }
    self.descriptions = item.descriptions?.map(\.value)
    self.posterURL = item.posterUrl
    self.kind = item._type.map(ShowKind.init(anime365Type:))
    self.myAnimeListScore = item.myAnimeListScore.flatMap { $0 > 0 ? $0 : nil }
    self.airingSeason = item.season.flatMap(AiringSeason.init(anime365SeasonLabel:))
  }
}
