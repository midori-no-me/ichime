import Anime365Kit
import IchimeSettings

public struct ShowTitle: Sendable {
  // MARK: Properties

  public let romaji: String?
  public let english: String?
  public let russian: String?
  public let fullTitle: String

  // MARK: Lifecycle

  public init(romaji: String? = nil, english: String? = nil, russian: String? = nil, fullTitle: String) {
    self.romaji = romaji
    self.english = english
    self.russian = russian
    self.fullTitle = fullTitle
  }

  public init(_ title: ComposedSeriesTitle) {
    self.init(romaji: title.romaji, russian: title.russian, fullTitle: title.fullTitle)
  }

  public init(_ titles: Components.Schemas.SeriesTitles, fullTitle: String) {
    self.init(
      romaji: titles.romaji,
      english: titles.en,
      russian: titles.ru,
      fullTitle: fullTitle,
    )
  }

  // MARK: Functions

  @MainActor
  public func preferredTitle(using repository: PreferredTitleLanguageRepository) -> String {
    let preferredTitle =
      switch repository.get() {
      case .romaji: self.romaji
      case .english: self.english
      case .russian: self.russian
      }

    return preferredTitle ?? self.romaji ?? self.fullTitle
  }
}
