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
    case other(String)

    // MARK: Static Properties

    private static let knownAPITypes: [String: Self] = [
      "subRu": .russianSubtitles,
      "voiceRu": .russianDub,
      "subEn": .englishSubtitles,
      "voiceEn": .englishDub,
      "subUk": .ukrainianSubtitles,
      "voiceUk": .ukrainianDub,
      "raw": .original,
      "subJa": .japaneseSubtitles,
    ]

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
      case .other: .other
      }
    }

    public var title: String {
      if case .other(let apiType) = self {
        return "\(self.preference.title) (\(apiType))"
      }

      return self.preference.title
    }

    // MARK: Lifecycle

    init(apiType: String) {
      self = Self.knownAPITypes[apiType] ?? .other(apiType)
    }

    // MARK: Static Functions

    static func apiTypes(for preferences: [EpisodeTranslationType]) -> [String]? {
      guard !preferences.isEmpty, !preferences.contains(.other) else { return nil }
      return Self.knownAPITypes.filter { preferences.contains($0.value.preference) }.keys.sorted()
    }
  }

  private struct MissingFields: LocalizedError {
    var errorDescription: String? { String(localized: "В ответе API не хватает данных о переводе.") }
  }

  // MARK: Properties

  public let id: Int
  public let kind: Kind
  public let typeKind: String?
  public let typeLang: String?
  public let author: String
  public let height: Int
  public let isBluRay: Bool

  let episodeID: Int
  let seriesID: Int?
  let priority: Int

  // MARK: Computed Properties

  public var isSubtitleTranslation: Bool { self.typeKind == "sub" }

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
