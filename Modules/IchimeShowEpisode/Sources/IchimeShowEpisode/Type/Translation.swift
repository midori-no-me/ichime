import Anime365Kit
import Foundation
import IchimeShow

public struct Translation: Sendable {
  // MARK: Properties

  public let id: Int?
  public let kind: EpisodeTranslation.Kind?
  public let typeKind: String?
  public let typeLang: String?
  public let author: String?
  public let height: Int?
  public let isBluRay: Bool?
  public let priority: Int?
  public let seriesID: Int?
  public let episodeID: Int?
  public let episodeLabel: String?
  public let episodeTitle: String?
  public let showTitle: ShowTitle?
  public let posterURL: URL?

  // MARK: Lifecycle

  init(_ item: Components.Schemas.TranslationWithOptionalFields) {
    self.id = item.id
    self.kind = item._type.map(EpisodeTranslation.Kind.init(apiType:))
    self.typeKind = item.typeKind
    self.typeLang = item.typeLang
    self.author = Self.nonEmpty(item.authorsSummary)
    self.height = item.height
    self.isBluRay = item.qualityType.map { $0 == "bd" }
    self.priority = item.priority
    self.seriesID = item.seriesId
    self.episodeID = item.episode?.id
    self.episodeLabel = item.episode?.episodeFull
    self.episodeTitle = Self.nonEmpty(item.episode?.episodeTitle)
    self.showTitle = item.series.map { ShowTitle($0.titles) }
    self.posterURL = item.series?.posterUrlSmall
  }

  // MARK: Static Functions

  private static func nonEmpty(_ value: String?) -> String? {
    guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
    return value
  }
}
