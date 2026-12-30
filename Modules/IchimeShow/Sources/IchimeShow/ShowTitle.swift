import Anime365Kit
import Foundation
import IchimeSettings
import OrderedCollections

public struct ShowTitle: Codable, Hashable, Sendable {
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

  public func preferredTitle(using order: OrderedSet<PreferredTitleLanguage>) -> String {
    self.orderedTitles(using: order).values.first ?? self.fallbackTitle ?? "???"
  }

  public func secondaryTitle(using order: OrderedSet<PreferredTitleLanguage>) -> String? {
    self.orderedTitles(using: order).values.dropFirst().first
  }

  public func orderedTitles(
    using order: OrderedSet<PreferredTitleLanguage>
  ) -> OrderedDictionary<PreferredTitleLanguage, String> {
    var titles: OrderedDictionary<PreferredTitleLanguage, String> = [:]
    var seenTitles: Set<String> = []
    for language in order {
      let title =
        switch language {
        case .japanese: self.japanese
        case .romaji: self.romaji
        case .english: self.english
        case .russian: self.russian
        }
      guard let title, seenTitles.insert(title).inserted else { continue }

      titles[language] = title
    }
    return titles
  }
}
