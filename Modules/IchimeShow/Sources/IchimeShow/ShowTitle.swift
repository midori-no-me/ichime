import Anime365Kit
import Foundation
import IchimeSettings

public enum TitleLanguage: String, Sendable {
  case japanese = "на японском"
  case romaji = "ромадзи"
  case english = "на английском"
  case russian = "на русском"
}

public struct ShowTitle: Sendable {
  // MARK: Properties

  public let japanese: String?
  public let romaji: String?
  public let english: String?
  public let russian: String?

  private let fallbackTitle: String?

  // MARK: Computed Properties

  var hasLocalizedTitle: Bool {
    self.japanese != nil || self.romaji != nil || self.english != nil || self.russian != nil
  }

  // MARK: Lifecycle

  public init(_ titles: Components.Schemas.SeriesTitles) {
    self.japanese = Self.normalizedTitle(titles.ja)
    self.romaji = Self.normalizedTitle(titles.romaji)
    self.english = Self.normalizedTitle(titles.en)
    self.russian = Self.normalizedTitle(titles.ru)
    self.fallbackTitle = nil
  }

  public init(_ title: ComposedSeriesTitle) {
    self.japanese = nil
    self.romaji = Self.normalizedTitle(title.romaji)
    self.english = nil
    self.russian = Self.normalizedTitle(title.russian)
    self.fallbackTitle = Self.normalizedTitle(title.fullTitle)
  }

  // MARK: Static Functions

  private static func normalizedTitle(_ value: String?) -> String? {
    guard let title = value?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return nil }
    return title
  }

  // MARK: Functions

  public func preferredTitle(using language: PreferredTitleLanguage) -> String {
    self.orderedTitles(preferredLanguage: language).first?.title ?? self.fallbackTitle ?? "???"
  }

  public func secondaryTitle(using language: PreferredTitleLanguage) -> String? {
    self.orderedTitles(preferredLanguage: language).dropFirst().first?.title
  }

  public func orderedTitles(preferredLanguage: PreferredTitleLanguage) -> [(language: TitleLanguage, title: String)] {
    let preferred: TitleLanguage =
      switch preferredLanguage {
      case .romaji: .romaji
      case .english: .english
      case .russian: .russian
      }

    let systemLanguage = Locale.preferredLanguages.first.flatMap { Locale.Language(identifier: $0).languageCode }
    let system: TitleLanguage = systemLanguage == .russian ? .russian : .english
    let priority: [TitleLanguage] = [preferred, .romaji, system, .english, .russian, .japanese]

    var seenTitles: Set<String> = []
    return priority.compactMap { language in
      let title =
        switch language {
        case .japanese: self.japanese
        case .romaji: self.romaji
        case .english: self.english
        case .russian: self.russian
        }
      guard let title, seenTitles.insert(title).inserted else { return nil }
      return (language, title)
    }
  }
}
