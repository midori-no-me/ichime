import Anime365Kit
import Foundation

public struct Show: Sendable {
  // MARK: Nested Types

  public struct Description: Sendable {
    public let source: String
    public let value: String
  }

  // MARK: Properties

  public let id: Int?
  public let title: ShowTitle?
  public let descriptions: [Description]
  public let posterURL: URL?
  public let kind: ShowKind?
  public let myAnimeListScore: Double?
  public let airingSeason: AiringSeason?

  // MARK: Lifecycle

  init(_ item: Components.Schemas.SeriesWithOptionalFields) {
    self.id = item.id
    self.title = item.titles.map(ShowTitle.init) ?? item.title.map { ShowTitle(ComposedSeriesTitle($0)) }
    self.descriptions = item.descriptions?.map { Description(source: $0.source, value: $0.value) } ?? []
    self.posterURL = item.posterUrl
    self.kind = item._type.map(ShowKind.init(anime365Type:))
    self.myAnimeListScore = item.myAnimeListScore.flatMap { $0 > 0 ? $0 : nil }
    self.airingSeason = item.season.flatMap(AiringSeason.init(anime365SeasonLabel:))
  }
}
