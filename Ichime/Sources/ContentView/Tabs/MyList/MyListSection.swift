import Foundation

enum MyListSection: Comparable, Hashable {
  case letter(String?)
  case score(Int?)
  case month(Date?)

  // MARK: Static Computed Properties

  private static var monthFormat: Date.FormatStyle {
    Date.FormatStyle(capitalizationContext: .standalone)
      .month(.wide)
      .year()
  }

  // MARK: Computed Properties

  var label: String {
    switch self {
    case .letter(let letter): letter ?? "#"
    case .score(let score): score.map { String(localized: "Оценка \($0)") } ?? String(localized: "Без оценки")
    case .month(let month):
      month?.formatted(Self.monthFormat)
        ?? String(localized: "Без даты")
    }
  }

  #if os(tvOS)
    var indexLabel: String? {
      switch self {
      case .letter:
        self.label
      case .score(let score):
        score.map { String($0) } ?? "∅"
      case .month:
        nil
      }
    }
  #endif

  var hasValue: Bool {
    switch self {
    case .letter(let value): value != nil
    case .score(let value): value != nil
    case .month(let value): value != nil
    }
  }

  private var kind: Int {
    switch self {
    case .letter: 0
    case .score: 1
    case .month: 2
    }
  }

  // MARK: Static Functions

  static func < (lhs: Self, rhs: Self) -> Bool {
    switch (lhs, rhs) {
    case (.letter(let left), .letter(let right)):
      guard let left else { return false }
      guard let right else { return true }

      let order = left.localizedStandardCompare(right)
      return order == .orderedSame ? left < right : order == .orderedAscending
    case (.score(let left), .score(let right)):
      return (left ?? 0) > (right ?? 0)
    case (.month(let left), .month(let right)):
      return (left ?? .distantPast) > (right ?? .distantPast)
    default:
      return lhs.kind < rhs.kind
    }
  }
}
