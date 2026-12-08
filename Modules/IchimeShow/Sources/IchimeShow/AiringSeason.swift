import Foundation

public enum CalendarSeason: Int, CaseIterable, Sendable {
  case winter
  case spring
  case summer
  case autumn
}

public struct AiringSeason: Hashable, Sendable {
  // MARK: Properties

  public let season: CalendarSeason
  public let year: Int

  // MARK: Computed Properties

  public var cardLabel: String {
    let year = String(self.year)

    return switch self.season {
    case .winter: String(localized: "Зима \(year)")
    case .spring: String(localized: "Весна \(year)")
    case .summer: String(localized: "Лето \(year)")
    case .autumn: String(localized: "Осень \(year)")
    }
  }

  public var anime365Name: String {
    let name =
      switch self.season {
      case .winter: "winter"
      case .spring: "spring"
      case .summer: "summer"
      case .autumn: "autumn"
      }

    return "\(name)_\(self.year)"
  }

  // MARK: Lifecycle

  public init(season: CalendarSeason, year: Int) {
    self.season = season
    self.year = year
  }

  public init?(anime365SeasonLabel label: String) {
    let parts = label.split(whereSeparator: \.isWhitespace)
    guard parts.count == 2, let year = Int(parts[1]), year > 0 else { return nil }

    let season: CalendarSeason
    switch parts[0] {
    case "Зима": season = .winter
    case "Весна": season = .spring
    case "Лето": season = .summer
    case "Осень": season = .autumn
    default: return nil
    }

    self.init(season: season, year: year)
  }

  // MARK: Static Functions

  public static func current(at date: Date = .now, timeZone: TimeZone = .current) -> Self {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    let month = calendar.component(.month, from: date)
    let year = calendar.component(.year, from: date)
    return Self(season: CalendarSeason.allCases[(month - 1) / 3], year: year)
  }

  // MARK: Functions

  public func shifted(by offset: Int) -> Self {
    let seasons = CalendarSeason.allCases
    let (years, remainder) = offset.quotientAndRemainder(dividingBy: seasons.count)
    let index = self.season.rawValue + remainder
    let yearAdjustment = index < 0 ? -1 : index / seasons.count
    let wrappedIndex = (index + seasons.count) % seasons.count
    return Self(season: seasons[wrappedIndex], year: self.year + years + yearAdjustment)
  }
}
