import Anime365Kit
import Foundation
import IchimeSettings

public struct ShowTitle: Sendable {
  // MARK: Properties

  public let romaji: String
  public let english: String?
  public let russian: String?

  // MARK: Lifecycle

  public init(_ titles: Components.Schemas.SeriesTitles) {
    self.romaji = titles.romaji
    self.english = titles.en
    self.russian = titles.ru
  }

  public init(_ title: ComposedSeriesTitle) {
    self.romaji = title.romaji ?? title.fullTitle
    self.english = nil
    self.russian = title.russian
  }

  // MARK: Functions

  public func preferredTitle(using language: PreferredTitleLanguage) -> String {
    self.orderedTitles(preferredLanguage: language).first ?? ""
  }

  public func secondaryTitle(using language: PreferredTitleLanguage) -> String? {
    self.orderedTitles(preferredLanguage: language).dropFirst().first
  }

  public func orderedTitles(preferredLanguage: PreferredTitleLanguage) -> [String] {
    let preferred: String? =
      switch preferredLanguage {
      case .romaji: self.romaji
      case .english: self.english
      case .russian: self.russian
      }

    let systemLanguage = Locale.preferredLanguages.first.flatMap { Locale.Language(identifier: $0).languageCode }
    let systemTitle = systemLanguage == .russian ? self.russian : self.english
    let candidates = [preferred, self.romaji, systemTitle, self.english, self.russian]

    var titles: [String] = []
    for case let candidate? in candidates {
      let title = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
      if !title.isEmpty && !titles.contains(title) {
        titles.append(title)
      }
    }

    return titles
  }
}
