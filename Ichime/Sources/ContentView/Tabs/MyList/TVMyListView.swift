#if os(tvOS)
  import IchimeAnalytics
  import IchimeAuthSession
  import IchimeCore
  import IchimeLibrary
  import IchimeSettings
  import IchimeUtils
  import OrderedCollections
  import SwiftUI

  struct TVMyListView: View {
    // MARK: Nested Types

    private typealias Sections = OrderedDictionary<MyListSection?, [MyListEntry]>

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

    private struct Category: Identifiable {
      // MARK: Properties

      let status: MyListStatus?

      // MARK: Computed Properties

      var id: MyListStatus? { self.status }

      var label: String { self.status?.label ?? String(localized: "Все тайтлы") }
    }

    // MARK: SwiftUI Properties

    @Environment(.activeWebsite) private var activeWebsite
    @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
    @Environment(\.myListSyncService) private var myListSyncService
    @Environment(.authSession) private var authSession
    @Environment(\.preferredTitleLanguageOrder) private var titleLanguages
    @AppStorage("myListSort") private var sort: MyListSort = .title
    @AppStorage("myListSortReversed") private var reversesSort = false
    @State private var selectedCategory: Category?
    @State private var selectedEntry: MyListEntry?
    @State private var refreshFailure: (sessionID: UUID, error: any Error)?

    // MARK: Properties

    @MyListEntriesQuery private var myListEntries: [Int: MyListEntry]
    private let metadataIconSpacing: CGFloat = 8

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

    // MARK: Content Properties

    var body: some View {
      let loadState = self.loadState
      let sections = self.selectedCategory.map { self.sections(for: $0, loadState: loadState) } ?? Sections()

      VStack(spacing: 48) {
        if case .loaded(let entries) = loadState {
          let entriesByStatus = Dictionary(grouping: entries, by: \.status)

          self.statusCardButton(for: nil, count: entries.count)

          HStack(spacing: 48) {
            ForEach(MyListStatus.allCases, id: \.self) { status in
              self.statusCardButton(for: status, count: entriesByStatus[status, default: []].count)
            }
          }
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
      .adaptiveSheet(item: self.$selectedCategory) { category in
        self.categorySheet(for: category, sections: sections, loadState: loadState)
      }
      .overlay {
        self.statusView(loadState, isEmpty: false)
          .id(loadState.phase)
          .transition(.opacity)
      }
      .animation(.default, value: loadState.phase)
      .onAppear {
        self.refreshFailure = nil
        self.reportAnalyticsEvent(.screenView(.myList(website: self.activeWebsite)))
      }
      .refreshable {
        Task { await self.refresh() }
      }
    }

    // MARK: Content Methods

    private func categorySheet(for category: Category, sections: Sections, loadState: LoadState) -> some View {
      NavigationStack {
        List {
          ForEach(sections.elements, id: \.key) { section, entries in
            if let section {
              Section(section.label) {
                ForEach(entries) { entry in
                  self.row(entry)
                }
              }
              .sectionIndexLabel(section.indexLabel)
            }
            else {
              ForEach(entries) { entry in
                self.row(entry)
              }
            }
          }
        }
        .toolbar {
          ToolbarItem {
            TVMyListSortMenu(sort: self.$sort, reversesSort: self.$reversesSort)
          }
        }
        .listStyle(.plain)
        .navigationTitle(category.label)
        .overlay {
          self.statusView(loadState, isEmpty: sections.isEmpty)
        }
        .adaptiveSheet(item: self.$selectedEntry) { entry in
          MyListEntrySheet(showID: entry.id)
        }
      }
    }

    private func statusCardButton(for status: MyListStatus?, count: Int) -> some View {
      let category = Category(status: status)

      return Button {
        self.selectedCategory = category
      } label: {
        VStack {
          Text(count, format: .number.grouping(.never))
            .fontDesign(.rounded)
            .lineLimit(1)
            .minimumScaleFactor(0.25)
            .font(.largeTitle.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding()
            .frame(maxWidth: .infinity, alignment: .topTrailing)

          Text(category.label)
            .fontWeight(.semibold)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }

        .background(.quaternary.opacity(0.7))
        .background(
          RadialGradient(
            gradient: Gradient(colors: [status?.color ?? .clear, .clear]),
            center: .bottomLeading,
            startRadius: 0,
            endRadius: 384,
          ).opacity(0.5)
        )
        .hoverEffect(.highlight)
      }
      .buttonStyle(.borderless)
    }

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
            ContentUnavailableView {
              Label("Список пуст", systemImage: "rectangle.stack")
            } actions: {
              Button("Обновить") {
                Task { await self.refresh() }
              }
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

    private func statusPlaceholder<Content: View>(@ViewBuilder content: () -> Content) -> some View {
      content()
        .focusable()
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
      .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Functions

    private func sections(for category: Category, loadState: LoadState) -> Sections {
      guard case .loaded(let entries) = loadState else { return Sections() }

      let categoryEntries = category.status.map { status in entries.filter { $0.status == status } } ?? entries
      return self.sort.sections(for: categoryEntries, reversed: self.reversesSort) { entry in
        entry.title.preferredTitle(using: self.titleLanguages)
      }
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
