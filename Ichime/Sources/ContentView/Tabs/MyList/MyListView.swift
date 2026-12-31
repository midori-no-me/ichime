#if os(iOS)
  import Anime365Kit
  import IchimeAnalytics
  import IchimeAuthSession
  import IchimeCore
  import IchimeLibrary
  import IchimeSettings
  import IchimeUtils
  import OrderedCollections
  import SwiftUI

  struct MyListView: View {
    // MARK: Nested Types

    private enum LoadState {
      case loading
      case syncing
      case loaded([MyListEntry])
      case failed(any Error)
      case authenticationRequired

      // MARK: Nested Types

      enum Phase: Equatable {
        case loading
        case syncing
        case loaded
        case failed
        case authenticationRequired
      }

      // MARK: Computed Properties

      var phase: Phase {
        switch self {
        case .loading: .loading
        case .syncing: .syncing
        case .loaded: .loaded
        case .failed: .failed
        case .authenticationRequired: .authenticationRequired
        }
      }
    }

    private typealias Sections = OrderedDictionary<MyListSection?, [MyListEntry]>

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

    @AppStorage("myListSort") private var sort: MyListSort = .title
    @AppStorage("myListSortReversed") private var reversesSort = false

    @State private var selectedEntry: MyListEntry?

    @Environment(.activeWebsite) private var activeWebsite
    @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
    @Environment(\.myListSyncService) private var myListSyncService
    @Environment(.authSession) private var authSession
    @Environment(\.preferredTitleLanguageOrder) private var titleLanguages
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
    @AppStorage("myListColumns") private var columnCustomization: TableColumnCustomization<MyListEntry>
    @AppStorage("myListFilter") private var filter: MyListStatus?
    @State private var searchText = ""
    @State private var refreshFailure: (sessionID: UUID, error: any Error)?

    // MARK: Properties

    @MyListEntriesQuery private var myListEntries: [Int: MyListEntry]
    private let metadataIconSpacing: CGFloat = 4

    // MARK: Computed Properties

    private var loadState: LoadState {
      guard self.authSession.currentUser != nil else { return .authenticationRequired }

      if let error = self.myListSyncService.storageError {
        return .failed(error)
      }
      guard self.myListSyncService.isStorageReady else {
        return .loading
      }

      if self.myListSyncService.isSyncing {
        return .syncing
      }

      if let failure = self.refreshFailure, failure.sessionID == self.authSession.sessionID {
        return .failed(failure.error)
      }

      switch self.$myListEntries.result {
      case .success(let entries): return .loaded(entries)
      case .failure(let error): return .failed(error)
      }
    }

    private var searchQuery: String {
      self.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var showsCompactMetadata: Bool {
      self.horizontalSizeClass == .compact
    }

    private var tableSortOrder: Binding<[MyListSortComparator]> {
      Binding {
        var comparator = self.comparator(for: self.sort)
        if self.reversesSort {
          comparator.order = comparator.order == .forward ? .reverse : .forward
        }
        return [comparator]
      } set: { comparators in
        guard let comparator = comparators.first else { return }

        withAnimation {
          self.sort = comparator.sort
          self.reversesSort = comparator.order != comparator.sort.defaultOrder
        }
      }
    }

    // MARK: Content Properties

    var body: some View {
      let loadState = self.loadState

      self.listContent(loadState)
        .animation(.default, value: loadState.phase)
        .onAppear {
          self.refreshFailure = nil
          self.reportAnalyticsEvent(.screenView(.myList(website: self.activeWebsite)))
        }
        .refreshable {
          Task { await self.refresh() }
        }
        // Apply .searchable after .refreshable to prevent layout bugs.
        .searchable(text: self.$searchText, prompt: "Поиск по списку")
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

    @ViewBuilder
    private func statusView(_ loadState: LoadState, isEmpty: Bool) -> some View {
      switch loadState {
      case .loading:
        self.statusPlaceholder { ProgressView() }
      case .syncing:
        self.statusPlaceholder { ProgressView("Синхронизация") }
      case .failed(let error):
        ErrorContentUnavailableView(error) {
          Button("Обновить") {
            Task { await self.refresh() }
          }
        }
      case .authenticationRequired:
        self.statusPlaceholder {
          ContentUnavailableView(
            "Войдите в аккаунт",
            systemImage: "person.crop.circle",
            description: Text("После входа здесь появится ваш список Anime 365."),
          )
        }
      case .loaded:
        if isEmpty {
          self.statusPlaceholder {
            if self.searchQuery.isEmpty {
              ContentUnavailableView {
                Label("Список пуст", systemImage: "rectangle.stack")
              } actions: {
                Button("Обновить") {
                  Task { await self.refresh() }
                }
              }
            }
            else {
              ContentUnavailableView.search(text: self.searchQuery)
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
    }

    private func listContent(_ loadState: LoadState) -> some View {
      let sections =
        if case .loaded(let entries) = loadState {
          self.visibleSections(for: entries)
        }
        else {
          Sections()
        }
      let isEmpty = sections.isEmpty
      let entryCount = sections.values.reduce(0) { $0 + $1.count }

      return self.scrollableView(sections)
        .navigationTitle("Мой список")
        .navigationSubtitle(self.subtitle(entryCount: entryCount))
        .toolbar {
          ToolbarItemGroup {
            MyListFilterMenu(filter: self.$filter)

            MyListSortMenu(sort: self.$sort, reversesSort: self.$reversesSort)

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
                  filter: self.filter?.websiteFilter,
                )
              )
            }
          }
        }
        .adaptiveSheet(item: self.$selectedEntry) { entry in
          MyListEntrySheet(showID: entry.id)
        }
        .overlay {
          self.statusView(loadState, isEmpty: isEmpty)
            .id(loadState.phase)
            .transition(.opacity)
        }
    }

    private func statusPlaceholder<Content: View>(@ViewBuilder content: () -> Content) -> some View {
      content()
        .allowsHitTesting(false)
    }

    private func scrollableView(_ sections: Sections) -> some View {
      Table(of: MyListEntry.self, sortOrder: self.tableSortOrder, columnCustomization: self.$columnCustomization) {
        TableColumn("Название", sortUsing: self.comparator(for: .title)) { entry in
          self.row(entry)
            .buttonStyle(.plain)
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

    private func rowDetails(_ entry: MyListEntry) -> some View {
      ShowTableRow(
        imageURL: entry.posterURL,
        smallImageURL: nil,
        primaryTitle: entry.title.preferredTitle(using: self.titleLanguages),
        secondaryTitle: entry.title.secondaryTitle(using: self.titleLanguages),
      ) {
        MyListStatusLabel(status: entry.status)
          .labelIconToTitleSpacing(self.metadataIconSpacing)

        if self.showsCompactMetadata {
          if let date = self.sort.date(for: entry) {
            Text(date, format: MyListDateFormatter(style: .compact))
          }

          if let episodes = self.sort.episodeCount(for: entry) {
            Text("\(episodes) эп.")
          }

          if let score = entry.score {
            MyListScoreLabel(score: score, iconSpacing: self.metadataIconSpacing)
          }
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Functions

    private func sortedSections(for entries: [MyListEntry]) -> Sections {
      self.sort.sections(for: entries, reversed: self.reversesSort) { entry in
        entry.title.preferredTitle(using: self.titleLanguages)
      }
    }

    private func visibleSections(for entries: [MyListEntry]) -> Sections {
      let filter = self.filter
      let query = self.searchQuery
      let filteredEntries = entries.filter { entry in
        guard filter == nil || entry.status == filter else { return false }

        return query.isEmpty
          || entry.title.orderedTitles(using: self.titleLanguages).values.contains {
            $0.localizedStandardContains(query)
          }
      }

      return self.sortedSections(for: filteredEntries)
    }

    private func comparator(for sort: MyListSort) -> MyListSortComparator {
      MyListSortComparator(sort: sort, titleLanguages: self.titleLanguages, order: sort.defaultOrder)
    }

    private func columnVisibility(_ column: Column) -> Binding<Bool> {
      Binding {
        let visibility = self.columnCustomization[visibility: column.rawValue]
        return (visibility == .automatic ? column.defaultVisibility : visibility) == .visible
      } set: { isVisible in
        withAnimation {
          self.columnCustomization[visibility: column.rawValue] = isVisible ? .visible : .hidden
        }
      }
    }

    private func subtitle(entryCount: Int) -> Text {
      let filterLabel = self.filter?.label ?? String(localized: "Все тайтлы")
      if self.showsCompactMetadata {
        return Text("\(filterLabel): \(entryCount) • \(self.sort.label)")
      }
      return Text("\(filterLabel): \(entryCount)")
    }

    private func refresh() async {
      guard !Task.isCancelled else { return }

      let sessionID = self.authSession.sessionID
      self.refreshFailure = nil

      do {
        try await self.myListSyncService.sync()
      }
      catch {
        guard !Task.isCancelled, self.authSession.sessionID == sessionID else { return }

        self.refreshFailure = (sessionID, error)
      }
    }
  }

  private struct MyListEntrySheet: View {
    // MARK: SwiftUI Properties

    @Environment(\.dismiss) private var dismiss

    // MARK: Properties

    let showID: Int

    // MARK: Content Properties

    var body: some View {
      VStack {
        Text("ID тайтла: \(self.showID)")

        Button("Закрыть") {
          self.dismiss()
        }
      }
      .padding()
    }
  }
#endif
