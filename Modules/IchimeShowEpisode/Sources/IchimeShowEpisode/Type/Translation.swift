import Anime365Kit
import Foundation
import IchimeShow

public struct Translation: Sendable {
  // MARK: Nested Types

  public enum MediaKind: Sendable {
    case subtitles
    case voice
    case unknown(String)

    // MARK: Computed Properties

    public var rawValue: String {
      switch self {
      case .subtitles: "sub"
      case .voice: "voice"
      case .unknown(let value): value
      }
    }

    // MARK: Lifecycle

    init?(_ apiKind: Components.Schemas.TranslationKindOpen) {
      switch apiKind.value1 {
      case .sub: self = .subtitles
      case .voice: self = .voice
      case nil:
        guard let rawValue = apiKind.value2 else { return nil }

        self = .unknown(rawValue)
      }
    }
  }

  public enum Language: Sendable {
    case russian
    case english
    case ukrainian
    case japanese
    case unknown(String)

    // MARK: Computed Properties

    public var rawValue: String {
      switch self {
      case .russian: "ru"
      case .english: "en"
      case .ukrainian: "uk"
      case .japanese: "ja"
      case .unknown(let value): value
      }
    }

    // MARK: Lifecycle

    init?(_ apiLanguage: Components.Schemas.TranslationLanguageOpen) {
      switch apiLanguage.value1 {
      case .ru: self = .russian
      case .en: self = .english
      case .uk: self = .ukrainian
      case .ja: self = .japanese
      case nil:
        guard let rawValue = apiLanguage.value2 else { return nil }

        self = .unknown(rawValue)
      }
    }
  }

  // MARK: Properties

  public let id: Int?
  public let kind: EpisodeTranslation.Kind?
  public let typeKind: MediaKind?
  public let typeLang: Language?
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
  public let smallPosterURL: URL?

  // MARK: Lifecycle

  init(_ item: Components.Schemas.TranslationWithOptionalFields) {
    self.id = item.id
    self.kind = item._type.flatMap(EpisodeTranslation.Kind.init)
    self.typeKind = item.typeKind.flatMap(MediaKind.init)
    self.typeLang = item.typeLang.flatMap(Language.init)
    self.author = Self.nonEmpty(item.authorsSummary)
    self.height = item.height
    self.isBluRay = item.qualityType?.value1.map { $0 == .bd }
    self.priority = item.priority
    self.seriesID = item.seriesId
    self.episodeID = item.episode?.id
    self.episodeLabel = item.episode?.episodeFull
    self.episodeTitle = Self.nonEmpty(item.episode?.episodeTitle)
    self.showTitle = item.series.map { ShowTitle($0.titles) }
    self.posterURL = item.series?.posterUrl
    self.smallPosterURL = item.series?.posterUrlSmall
  }

  // MARK: Static Functions

  private static func nonEmpty(_ value: String?) -> String? {
    guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }

    return value
  }
}
