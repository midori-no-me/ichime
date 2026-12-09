import Anime365Kit
import Foundation

public enum ShowKind: Sendable {
  case tv
  case movie
  case ova
  case ona
  case special
  case tvSpecial
  case music
  case promotionalVideo
  case commercial

  // MARK: Computed Properties

  public var cardLabel: String? {
    switch self {
    case .tv: "TV"
    case .movie: String(localized: "Фильм")
    case .ova: "OVA"
    case .ona: "ONA"
    case .special: String(localized: "Спешл")
    case .tvSpecial: String(localized: "ТВ спешл")
    case .music: String(localized: "Клип")
    case .promotionalVideo: String(localized: "Проморолик")
    case .commercial: String(localized: "Реклама")
    }
  }

  // MARK: Lifecycle

  public init(anime365Type: Components.Schemas.SeriesType) {
    self =
      switch anime365Type {
      case .tv: .tv
      case .movie: .movie
      case .ova: .ova
      case .ona: .ona
      case .special: .special
      case .tvSpecial: .tvSpecial
      case .music: .music
      case .pv: .promotionalVideo
      case .cm: .commercial
      }
  }
}
