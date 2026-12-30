import Foundation
import IchimeLibrary
import IchimeSettings
import OrderedCollections

enum MyListSort: String, CaseIterable {
  case title
  case episodes
  case score
  case addedAt
  case watchedAt
  case updatedAt

  // MARK: Computed Properties

  var label: String {
    switch self {
    case .title: String(localized: "По названию")
    case .episodes: String(localized: "По числу серий")
    case .score: String(localized: "По оценке")
    case .addedAt: String(localized: "По дате добавления")
    case .watchedAt: String(localized: "По дате просмотра")
    case .updatedAt: String(localized: "По дате обновления")
    }
  }

  var defaultOrder: SortOrder { self == .title ? .forward : .reverse }

  // MARK: Functions

  func orderLabel(reversed: Bool) -> String {
    switch self {
    case .title:
      reversed ? String(localized: "Я-А, Z-A") : String(localized: "A-Z, А-Я")
    case .episodes, .score:
      reversed ? String(localized: "По возрастанию") : String(localized: "По убыванию")
    case .addedAt, .watchedAt, .updatedAt:
      reversed ? String(localized: "От давних к недавним") : String(localized: "От недавних к давним")
    }
  }

  func sections(
    for entries: [MyListEntry],
    reversed: Bool,
    titleForEntry: (MyListEntry) -> String,
  ) -> OrderedDictionary<MyListSection?, [MyListEntry]> {
    let titledEntries = entries.map { (entry: $0, title: titleForEntry($0)) }
    var grouped = OrderedDictionary(grouping: titledEntries) { item -> MyListSection? in
      switch self {
      case .title:
        guard let first = item.title.first, first.isLetter else { return .letter(nil) }

        return .letter(first.uppercased())
      case .episodes:
        return nil
      case .score:
        return .score(item.entry.score)
      case .addedAt, .watchedAt, .updatedAt:
        let month = self.date(for: item.entry).flatMap { Calendar.current.dateInterval(of: .month, for: $0)?.start }
        return .month(month)
      }
    }

    grouped.sort { lhs, rhs in
      guard let left = lhs.key, let right = rhs.key else { return false }

      if left.hasValue != right.hasValue {
        return left.hasValue
      }
      return reversed ? right < left : left < right
    }

    return grouped.mapValues { entries in
      entries.sorted { lhs, rhs in
        if self == .episodes {
          let order = MyListSortComparator.compareValues(
            self.episodeCount(for: lhs.entry),
            self.episodeCount(for: rhs.entry),
            order: reversed ? .forward : self.defaultOrder,
          )
          if order != .orderedSame {
            return order == .orderedAscending
          }
        }
        if let left = self.date(for: lhs.entry),
          let right = self.date(for: rhs.entry),
          left != right
        {
          return reversed ? left < right : left > right
        }
        let order = lhs.title.localizedStandardCompare(rhs.title)
        if order == .orderedSame {
          return lhs.entry.id < rhs.entry.id
        }
        return order == (self == .title && reversed ? .orderedDescending : .orderedAscending)
      }
      .map(\.entry)
    }
  }

  func date(for entry: MyListEntry) -> Date? {
    switch self {
    case .title, .episodes, .score: nil
    case .addedAt: entry.addedAt
    case .watchedAt: entry.watchedAt
    case .updatedAt: entry.updatedAt
    }
  }

  func episodeCount(for entry: MyListEntry) -> Int? {
    entry.episodes > 0 ? entry.episodes : nil
  }
}

struct MyListSortComparator: SortComparator {
  // MARK: Properties

  let sort: MyListSort
  let titleLanguages: OrderedSet<PreferredTitleLanguage>
  var order: SortOrder

  // MARK: Static Functions

  fileprivate static func compareValues<Value: Comparable>(
    _ lhs: Value?,
    _ rhs: Value?,
    order: SortOrder,
  ) -> ComparisonResult {
    guard let lhs else { return rhs == nil ? .orderedSame : .orderedDescending }
    guard let rhs else { return .orderedAscending }
    guard lhs != rhs else { return .orderedSame }

    let isAscending = order == .forward ? lhs < rhs : rhs < lhs
    return isAscending ? .orderedAscending : .orderedDescending
  }

  // MARK: Functions

  func compare(_ lhs: MyListEntry, _ rhs: MyListEntry) -> ComparisonResult {
    switch self.sort {
    case .title:
      let left = lhs.title.preferredTitle(using: self.titleLanguages)
      let right = rhs.title.preferredTitle(using: self.titleLanguages)
      return self.order == .forward ? left.localizedStandardCompare(right) : right.localizedStandardCompare(left)
    case .episodes:
      return Self.compareValues(self.sort.episodeCount(for: lhs), self.sort.episodeCount(for: rhs), order: self.order)
    case .score:
      return Self.compareValues(lhs.score, rhs.score, order: self.order)
    case .addedAt, .watchedAt, .updatedAt:
      return Self.compareValues(self.sort.date(for: lhs), self.sort.date(for: rhs), order: self.order)
    }
  }
}
