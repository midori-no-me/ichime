import IchimeAnalytics
import IchimeAuthSession
import IchimeLibrary
import IchimeSettings
import IchimeShowCatalog
import IchimeUtils
import OrderedCollections
import SwiftUI

struct CalendarView: View {
  // MARK: Nested Types

  private enum Filter: String, CaseIterable {
    case all
    case myList

    // MARK: Computed Properties

    var title: LocalizedStringKey {
      switch self {
      case .all: "Все тайтлы"
      case .myList: "Смотрю и запланировано"
      }
    }
  }

  private enum LoadState {
    case loading
    case loaded([CalendarEpisode])
    case failed(any Error)
  }

  // MARK: SwiftUI Properties

  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(CatalogService.self) private var catalogService
  @Environment(.authSession) private var authSession
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL
  @Environment(\.preferredTitleLanguageOrder) private var titleLanguages
  @AppStorage("calendarFilter") private var savedFilter: Filter = .all
  @State private var searchText = ""
  @State private var loadState: LoadState = .loading
  @State private var loadID: UUID?

  // MARK: Properties

  @MyListEntriesQuery private var myListEntries: [Int: MyListEntry]

  // MARK: Computed Properties

  private var filter: Filter {
    self.authSession.currentUser == nil ? .all : self.savedFilter
  }

  private var searchQuery: String {
    self.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  // MARK: Content Properties

  var body: some View {
    Group {
      #if os(tvOS)
        self.scrollableView {
          TVToolbar(title: Text("Календарь"), subtitle: Text(self.filter.title)) {
            if self.authSession.currentUser != nil {
              self.filterMenu
            }
          }
        }
      #else
        self.scrollableView
          .navigationTitle("Календарь")
          .navigationSubtitle(Text(self.filter.title))
          .toolbar {
            if self.authSession.currentUser != nil {
              ToolbarItem {
                self.filterMenu
              }
            }
          }
      #endif
    }
    .overlay { self.statusView }
    .task(id: [self.websiteBaseURLs.anime365, self.shikimoriBaseURL]) {
      await self.load()
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.calendar))
    }
    .refreshable {
      await self.load(showLoading: false)
    }
    #if os(iOS)
      // Apply .searchable after .refreshable to prevent layout bugs.
      .searchable(text: self.$searchText, prompt: "Поиск по календарю")
    #endif
  }

  private var filterMenu: some View {
    let selection = Binding {
      self.filter
    } set: { filter in
      withAnimation {
        self.savedFilter = filter
      }
    }

    return Menu("Фильтр", systemImage: "line.3.horizontal.decrease") {
      Picker("Фильтр", selection: selection) {
        ForEach(Filter.allCases, id: \.self) { filter in
          Text(filter.title).tag(filter)
        }
      }
    }
  }

  @ViewBuilder
  private var statusView: some View {
    switch self.loadState {
    case .loading:
      ProgressView()
        .focusable()
    case .failed(let error):
      ErrorContentUnavailableView(error) {
        Button("Обновить") {
          Task { await self.load() }
        }
      }
    case .loaded(let episodes):
      let sections = self.visibleSections(for: episodes)

      if sections.isEmpty {
        if self.searchQuery.isEmpty {
          ContentUnavailableView {
            Label("Нет ближайших релизов", systemImage: "calendar")
          } actions: {
            Button("Обновить") {
              Task { await self.load() }
            }
          }
        }
        else {
          ContentUnavailableView.search(text: self.searchQuery)
        }
      }
    }
  }

  // MARK: Content Methods

  #if os(tvOS)
    private func scrollableView<Toolbar: View>(@ViewBuilder toolbar: () -> Toolbar) -> some View {
      ScrollView(.vertical) {
        LazyVStack(alignment: .leading, spacing: LayoutSpacing.section) {
          toolbar()

          if case .loaded(let episodes) = self.loadState {
            let sections = self.visibleSections(for: episodes)

            ForEach(sections.elements, id: \.key) { _, episodes in
              VStack(alignment: .leading) {
                Section(header: SectionHeader(Text(episodes[0].releaseDate, format: MyListDateFormatter()))) {
                  ScrollView(.horizontal) {
                    ShowCardHStack(cards: episodes, loadMore: nil, renderCard: self.card)
                  }
                  .scrollIndicators(.hidden)
                  .scrollClipDisabled()
                }
              }
              .focusSection()
            }
          }
        }
      }
      .scrollClipDisabled()
    }
  #else
    private var scrollableView: some View {
      List {
        if case .loaded(let episodes) = self.loadState {
          let sections = self.visibleSections(for: episodes)

          ForEach(sections.elements, id: \.key) { _, episodes in
            Section(header: Text(episodes[0].releaseDate, format: MyListDateFormatter())) {
              ForEach(episodes, id: \.self, content: self.row)
            }
          }
        }
      }
      .listStyle(.inset)
    }
  #endif

  #if os(tvOS)
    private func card(_ entry: CalendarEpisode) -> some View {
      NavigationLink(value: AppRoute.show(id: entry.show.id, title: entry.show.title)) {
        ShowCard(
          imageURL: entry.show.posterURL,
          smallImageURL: entry.show.smallPosterURL,
          topChip: String(localized: "\(entry.episode) эп."),
          bottomMetadata: [self.releaseTime(entry.releaseDate)],
          label: ShowTitleView(title: entry.show.title),
        )
      }
      .buttonStyle(.borderless)
    }
  #else
    private func row(_ entry: CalendarEpisode) -> some View {
      NavigationLink(value: AppRoute.show(id: entry.show.id, title: entry.show.title)) {
        ShowTableRow(
          imageURL: entry.show.posterURL,
          smallImageURL: entry.show.smallPosterURL,
          primaryTitle: entry.show.title.preferredTitle(using: self.titleLanguages),
          secondaryTitle: entry.show.title.secondaryTitle(using: self.titleLanguages),
        ) {
          if let myListEntry = self.myListEntries[entry.show.id] {
            MyListStatusLabel(status: myListEntry.status)
              .labelStyle(.titleAndIcon)
              .labelIconToTitleSpacing(LayoutSpacing.metadataIcon)
          }

          Text(verbatim: self.releaseTime(entry.releaseDate))

          Text("\(entry.episode) эп.")
        }
      }
    }
  #endif

  // MARK: Functions

  private func visibleSections(for episodes: [CalendarEpisode]) -> OrderedDictionary<String, [CalendarEpisode]> {
    let entries = self.filter == .myList ? self.myListEntries : nil
    let query = self.searchQuery
    let now = Date.now
    let visibleEpisodes = episodes.filter { episode in
      guard now <= episode.visibleUntil else { return false }
      guard
        query.isEmpty
          || episode.show.title.orderedTitles(using: self.titleLanguages).values.contains(where: {
            $0.localizedStandardContains(query)
          })
      else { return false }
      guard let entries else { return true }

      let status = entries[episode.show.id]?.status
      return status == .watching || status == .planned
    }
    let sortedEpisodes = visibleEpisodes.sorted {
      ($0.releaseDate, $0.show.id, $0.episode) < ($1.releaseDate, $1.show.id, $1.episode)
    }

    let calendar = Calendar.autoupdatingCurrent
    return OrderedDictionary(grouping: OrderedSet(sortedEpisodes)) { episode in
      calendar.startOfDay(for: episode.releaseDate).formatted(.iso8601)
    }
  }

  private func releaseTime(_ date: Date) -> String {
    date.formatted(date: .omitted, time: .shortened)
  }

  private func load(showLoading: Bool = true) async {
    guard !Task.isCancelled else { return }

    let id = UUID()
    self.loadID = id
    if showLoading {
      withAnimation {
        self.loadState = .loading
      }
    }

    do {
      let episodes = try await self.catalogService.loadCalendar(
        baseURL: self.websiteBaseURLs.anime365,
        shikimoriBaseURL: self.shikimoriBaseURL,
      )
      guard !Task.isCancelled, self.loadID == id else { return }

      withAnimation {
        self.loadState = .loaded(episodes)
      }
    }
    catch {
      guard !Task.isCancelled, self.loadID == id else { return }

      withAnimation {
        self.loadState = .failed(error)
      }
    }
  }
}
