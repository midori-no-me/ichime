import Foundation
import IchimeLibrary
import OrderedCollections

enum MyListSort: String, CaseIterable {
  case title
  case score
  case addedAt
  case watchedAt
  case updatedAt

  // MARK: Computed Properties

  var label: String {
    switch self {
    case .title: String(localized: "По названию")
    case .score: String(localized: "По оценке")
    case .addedAt: String(localized: "По дате добавления")
    case .watchedAt: String(localized: "По дате просмотра")
    case .updatedAt: String(localized: "По дате обновления")
    }
  }

  // MARK: Functions

  func sections(
    for entries: [MyListEntry],
    titleForEntry: (MyListEntry) -> String,
  ) -> OrderedDictionary<MyListSection, [MyListEntry]> {
    let titledEntries = entries.map { (entry: $0, title: titleForEntry($0)) }
    var grouped = OrderedDictionary(grouping: titledEntries) { item -> MyListSection in
      switch self {
      case .title:
        guard let first = item.title.first, first.isLetter else { return .letter(nil) }
        return .letter(first.uppercased())
      case .score:
        return .score(item.entry.score)
      case .addedAt, .watchedAt, .updatedAt:
        let month = self.date(for: item.entry).flatMap { Calendar.current.dateInterval(of: .month, for: $0)?.start }
        return .month(month)
      }
    }

    grouped.sort()

    return grouped.mapValues { entries in
      entries.sorted { lhs, rhs in
        if self != .title, self != .score, let left = self.date(for: lhs.entry), let right = self.date(for: rhs.entry),
          left != right
        {
          return left > right
        }
        let order = lhs.title.localizedStandardCompare(rhs.title)
        return order == .orderedSame ? lhs.entry.id < rhs.entry.id : order == .orderedAscending
      }
      .map(\.entry)
    }
  }

  func date(for entry: MyListEntry) -> Date? {
    switch self {
    case .title, .score: nil
    case .addedAt: entry.addedAt
    case .watchedAt: entry.watchedAt
    case .updatedAt: entry.updatedAt
    }
  }
}
