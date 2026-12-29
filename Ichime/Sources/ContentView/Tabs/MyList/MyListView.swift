#if os(iOS)
  import Anime365Kit
  import IchimeAuthSession
  import IchimeCore
  import IchimeLibrary
  import IchimeSettings
  import IchimeUtils
  import OrderedCollections
  import SwiftUI

  struct MyListView: View {
    // MARK: Nested Types

    private enum Column: String, CaseIterable {
      case episodes
      case score
      case addedAt
      case watchedAt
      case updatedAt

      // MARK: Computed Properties

      var title: LocalizedStringKey {
        switch self {
        case .episodes: "Серии"
        case .score: "Оценка"
        case .addedAt: "Добавлено"
        case .watchedAt: "Просмотрено"
        case .updatedAt: "Обновлено"
        }
      }

      var width: (min: CGFloat, ideal: CGFloat) {
        switch self {
        case .episodes: (48, 80)
        case .score: (50, 80)
        case .addedAt, .watchedAt, .updatedAt: (80, 126)
        }
      }

      var sort: MyListSort {
        switch self {
        case .episodes: .episodes
        case .score: .score
        case .addedAt: .addedAt
        case .watchedAt: .watchedAt
        case .updatedAt: .updatedAt
        }
      }

      var defaultVisibility: Visibility {
        switch self {
        case .episodes, .score: .visible
        case .addedAt, .watchedAt, .updatedAt: .hidden
        }
      }

      // MARK: Functions

      func value(for entry: MyListEntry) -> String? {
        let dateFormat = MyListDateFormatter(style: .compact)
        return switch self {
        case .episodes: self.sort.episodeCount(for: entry)?.formatted()
        case .score: entry.score?.formatted()
        case .addedAt: entry.addedAt?.formatted(dateFormat)
        case .watchedAt: entry.watchedAt?.formatted(dateFormat)
        case .updatedAt: entry.updatedAt?.formatted(dateFormat)
        }
      }
    }

    // MARK: SwiftUI Properties

    @Environment(\.preferredTitleLanguageOrder) private var titleLanguages
    @Environment(.authSession) private var authSession
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
    @AppStorage("myListColumns") private var columnCustomization: TableColumnCustomization<MyListEntry>
    @State private var selectedEntry: MyListEntry?

    // MARK: Properties

    private var options = MyListOptions()
    private let metadataIconSpacing: CGFloat = 4

    // MARK: Computed Properties

    private var tableSortOrder: Binding<[MyListSortComparator]> {
      Binding {
        var comparator = self.comparator(for: self.options.sort)
        if self.options.reversesSort {
          comparator.order = comparator.order == .forward ? .reverse : .forward
        }
        return [comparator]
      } set: { comparators in
        guard let comparator = comparators.first else { return }
        self.options.sort = comparator.sort
        self.options.reversesSort = comparator.order != comparator.sort.defaultOrder
      }
    }

    // MARK: Content Properties

    var body: some View {
      MyListContent(filter: self.options.filter, selectedEntry: self.$selectedEntry) { entries in
        self.list(entries: entries)
      }
    }

    private var columnsMenu: some View {
      Menu("Столбцы", systemImage: "ellipsis") {
        ForEach(Column.allCases, id: \.self) { column in
          Toggle(column.title, isOn: self.columnVisibility(column))
            .menuActionDismissBehavior(.disabled)
        }
      }
    }

    // MARK: Content Methods

    private func list(entries: [MyListEntry]) -> some View {
      let sections = self.options.sort.sections(for: entries, reversed: self.options.reversesSort) { entry in
        entry.title.preferredTitle(using: self.titleLanguages)
      }

      return self.scrollableContent(sections)
        .toolbar {
          ToolbarItemGroup {
            MyListFilterMenu(filter: self.options.$filter)

            MyListSortMenu(sort: self.options.$sort, reversesSort: self.options.$reversesSort)

            if self.horizontalSizeClass == .regular {
              self.columnsMenu
            }
          }

          ToolbarSpacer()

          if let user = self.authSession.currentUser {
            ToolbarItemGroup {
              ShareLink(
                item: animeListWebsiteURL(
                  baseURL: self.websiteBaseURLs.anime365,
                  userID: user.id,
                  filter: self.options.filter?.websiteFilter,
                )
              )
            }
          }
        }
        .navigationTitle("Мой список")
        .navigationSubtitle(self.subtitle(entryCount: entries.count))
    }

    private func scrollableContent(_ sections: OrderedDictionary<MyListSection?, [MyListEntry]>) -> some View {
      Table(of: MyListEntry.self, sortOrder: self.tableSortOrder, columnCustomization: self.$columnCustomization) {
        TableColumn("Название", sortUsing: self.comparator(for: .title)) { entry in
          self.row(entry)
        }
        .width(min: 160, ideal: 320)

        TableColumnForEach(Column.allCases, id: \.self) { column in
          TableColumn(column.title, sortUsing: self.comparator(for: column.sort)) { entry in
            if column == .score, let score = entry.score {
              MyListScoreLabel(score: score, iconSpacing: self.metadataIconSpacing)
            }
            else {
              Text(column.value(for: entry) ?? "—")
            }
          }
          .width(min: column.width.min, ideal: column.width.ideal, max: column.width.ideal)
          .customizationID(column.rawValue)
          .defaultVisibility(column.defaultVisibility)
        }
      } rows: {
        ForEach(sections.elements, id: \.key) { section, entries in
          if let section {
            Section(section.label) {
              ForEach(entries) { entry in
                TableRow(entry)
              }
            }
          }
          else {
            ForEach(entries) { entry in
              TableRow(entry)
            }
          }
        }
      }
    }

    private func row(_ entry: MyListEntry) -> some View {
      Button {
        self.selectedEntry = entry
      } label: {
        self.rowDetails(entry)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
    }

    private func rowDetails(_ entry: MyListEntry) -> some View {
      ShowTableRow(
        imageURL: entry.posterURL,
        smallImageURL: nil,
        primaryTitle: entry.title.preferredTitle(using: self.titleLanguages),
        secondaryTitle: entry.title.secondaryTitle(using: self.titleLanguages),
      ) {
        MyListStatusLabel(status: entry.status)
          .labelIconToTitleSpacing(self.metadataIconSpacing)

        if self.horizontalSizeClass == .compact {
          if let date = self.options.sort.date(for: entry) {
            Text(date, format: MyListDateFormatter(style: .compact))
              .foregroundStyle(.secondary)
          }

          if let episodes = self.options.sort.episodeCount(for: entry) {
            Text("\(episodes) эп.")
              .foregroundStyle(.secondary)
          }

          if let score = entry.score {
            MyListScoreLabel(score: score, iconSpacing: self.metadataIconSpacing)
          }
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Functions

    private func comparator(for sort: MyListSort) -> MyListSortComparator {
      MyListSortComparator(sort: sort, titleLanguages: self.titleLanguages, order: sort.defaultOrder)
    }

    private func columnVisibility(_ column: Column) -> Binding<Bool> {
      Binding {
        let visibility = self.columnCustomization[visibility: column.rawValue]
        return (visibility == .automatic ? column.defaultVisibility : visibility) == .visible
      } set: { isVisible in
        self.columnCustomization[visibility: column.rawValue] = isVisible ? .visible : .hidden
      }
    }

    private func subtitle(entryCount: Int) -> Text {
      if self.horizontalSizeClass == .compact {
        Text("\(self.options.filterLabel): \(entryCount) • \(self.options.sort.label)")
      }
      else {
        Text("\(self.options.filterLabel): \(entryCount)")
      }
    }
  }
#endif
