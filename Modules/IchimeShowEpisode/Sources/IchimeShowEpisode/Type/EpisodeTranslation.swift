import Anime365Kit
import Foundation
import IchimeSettings

public struct EpisodeTranslation: Identifiable, Sendable {
  // MARK: Nested Types

  public enum Kind: Hashable, Sendable {
    case russianSubtitles
    case russianDub
    case englishSubtitles
    case englishDub
    case ukrainianSubtitles
    case ukrainianDub
    case original
    case japaneseSubtitles
    case unknown(String)

    // MARK: Computed Properties

    public var preference: EpisodeTranslationType {
      switch self {
      case .russianSubtitles: .russianSubtitles
      case .russianDub: .russianDub
      case .englishSubtitles: .englishSubtitles
      case .englishDub: .englishDub
      case .ukrainianSubtitles: .ukrainianSubtitles
      case .ukrainianDub: .ukrainianDub
      case .original: .original
      case .japaneseSubtitles: .japaneseSubtitles
      case .unknown: .other
      }
    }

    public var title: String {
      if case .unknown(let apiType) = self {
        return "\(self.preference.title) (\(apiType))"
      }

      return self.preference.title
    }

    // MARK: Lifecycle

    init?(_ apiType: Components.Schemas.TranslationTypeOpen) {
      guard let kind = apiType.value1.map(Self.init(apiType:)) ?? apiType.value2.map(Self.unknown) else { return nil }

      self = kind
    }

    private init(apiType: Components.Schemas.TranslationType) {
      self =
        switch apiType {
        case .subRu: .russianSubtitles
        case .voiceRu: .russianDub
        case .subEn: .englishSubtitles
        case .voiceEn: .englishDub
        case .subUk: .ukrainianSubtitles
        case .voiceUk: .ukrainianDub
        case .raw: .original
        case .subJa: .japaneseSubtitles
        }
    }

    // MARK: Static Functions

    static func apiTypes(for preferences: [EpisodeTranslationType]) -> [String]? {
      guard !preferences.isEmpty, !preferences.contains(.other) else { return nil }

      return Components.Schemas.TranslationType.allCases
        .filter { preferences.contains(Self(apiType: $0).preference) }
        .map(\.rawValue).sorted()
    }
  }

  private struct MissingFields: LocalizedError {
    var errorDescription: String? { String(localized: "В ответе API не хватает данных о переводе.") }
  }

  // MARK: Properties

  public let id: Int
  public let kind: Kind
  public let typeKind: Translation.MediaKind?
  public let typeLang: Translation.Language?
  public let author: String
  public let height: Int
  public let isBluRay: Bool

  let episodeID: Int
  let seriesID: Int?
  let priority: Int

  // MARK: Computed Properties

  public var isSubtitleTranslation: Bool {
    if case .subtitles = self.typeKind { return true }
    return false
  }

  // MARK: Lifecycle

  init(_ translation: Translation, episodeID: Int) throws {
    guard let id = translation.id, let kind = translation.kind,
      let height = translation.height, let priority = translation.priority
    else { throw MissingFields() }

    self.id = id
    self.kind = kind
    self.typeKind = translation.typeKind
    self.typeLang = translation.typeLang
    self.author = translation.author ?? String(localized: "Неизвестный")
    self.height = height
    self.isBluRay = translation.isBluRay ?? false
    self.episodeID = episodeID
    self.seriesID = translation.seriesID
    self.priority = priority
  }
}
