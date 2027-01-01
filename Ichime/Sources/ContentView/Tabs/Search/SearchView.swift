import IchimeAnalytics
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeUtils
import OrderedCollections
import SwiftUI

struct SearchView: View {
  // MARK: Nested Types

  private typealias Pages = ShowCardPages<ShowPreview, Int>

  private struct Request: Equatable {
    let query: String
    let baseURL: URL
    let retryCount: Int
  }

  @MainActor
  private struct Results {
    let request: Request
    let pages = Pages()
  }

  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(.websitePreferences) private var websitePreferences
  @Environment(CatalogService.self) private var catalogService
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.appNavigationPath) private var appNavigationPath
  @Environment(\.preferredTitleLanguageOrder) private var titleLanguages

  @State private var searchText = ""
  @State private var retryCount = 0
  @State private var results: Results?

  // MARK: Computed Properties

  private var request: Request {
    Request(
      query: self.searchText.trimmingCharacters(in: .whitespacesAndNewlines),
      baseURL: self.websiteBaseURLs[self.activeWebsite],
      retryCount: self.retryCount,
    )
  }

  private var recentSearches: RecentSearchesRepository {
    self.websitePreferences[self.activeWebsite].recentSearches
  }

  private var currentResults: Results? {
    guard let results = self.results, results.request == self.request else { return nil }

    return results
  }

  private var loadState: Pages.LoadState {
    self.currentResults?.pages.state ?? .loading
  }

  // MARK: Content Properties

  var body: some View {
    let request = self.request

    self.scrollableView
      .overlay { self.statusView }
      .searchable(text: self.$searchText.animation(), prompt: "Поиск тайтлов")
      .searchSuggestions {
        if request.query.isEmpty {
          #if os(tvOS)
            ForEach(self.recentSearches.entries, id: \.query) { entry in
              self.recentSearchSuggestion(entry.query)
            }
          #else
            self.recentSearchSections(row: self.recentSearchSuggestion)
          #endif
        }
      }
      .task(id: request) {
        await self.search(request)
      }
      .onAppear {
        self.reportAnalyticsEvent(.screenView(.search(website: self.activeWebsite)))
      }
  }

  private var scrollableView: some View {
    List {
      #if os(tvOS)
        self.resultsSection
      #else
        if self.request.query.isEmpty {
          self.recentSearchSections(row: self.recentSearchButton)
        }
        else {
          self.resultsSection
        }
      #endif
    }
    #if os(tvOS)
      .listStyle(.plain)
    #else
      .listStyle(.inset)
      .navigationTitle("Поиск")
    #endif
  }

  @ViewBuilder
  private var resultsSection: some View {
    if let results = self.currentResults,
      case .loaded(let shows, let nextCursor) = self.loadState, !shows.isEmpty
    {
      Section("Результаты поиска") {
        self.resultButtons(shows.elements, results: results, hasMore: nextCursor != nil)
      }
    }
  }

  @ViewBuilder
  private var statusView: some View {
    let request = self.request

    if !request.query.isEmpty {
      switch self.loadState {
      case .loading:
        ProgressView()
          #if os(tvOS)
            .focusable()
          #endif
      case .loaded(let shows, _) where shows.isEmpty:
        ContentUnavailableView.search(text: request.query)
          #if os(tvOS)
            .focusable()
          #endif
      case .failed(let error):
        ErrorContentUnavailableView(error) {
          Button("Повторить") {
            withAnimation {
              self.retryCount += 1
            }
          }
        }
      case .loaded:
        EmptyView()
      }
    }
  }

  // MARK: Content Methods

  private func resultButtons(_ shows: [ShowPreview], results: Results, hasMore: Bool) -> some View {
    ForEach(shows, id: \.id) { show in
      let loadsMore = hasMore && show == shows.last

      self.resultButton(show, query: results.request.query)
        .task(id: loadsMore) {
          if loadsMore {
            await results.pages.loadMore { offset in
              try await self.loadPage(for: results.request, offset: offset)
            }
          }
        }
    }
  }

  #if !os(tvOS)
    private func recentSearchSections<Row: View>(@ViewBuilder row: @escaping (String) -> Row) -> some View {
      let calendar = Calendar.autoupdatingCurrent
      let sections = OrderedDictionary(grouping: self.recentSearches.entries) {
        calendar.startOfDay(for: $0.date)
      }

      return ForEach(sections.elements, id: \.key) { day, entries in
        Section {
          ForEach(entries, id: \.query) { entry in
            row(entry.query)
          }
        } header: {
          Text(day, format: MyListDateFormatter())
        }
      }
    }

    private func recentSearchButton(_ query: String) -> some View {
      Button {
        withAnimation {
          self.searchText = query
        }
      } label: {
        self.recentSearchLabel(query)
      }
    }
  #endif

  private func recentSearchSuggestion(_ query: String) -> some View {
    self.recentSearchLabel(query)
      .searchCompletion(query)
  }

  private func recentSearchLabel(_ query: String) -> some View {
    Label {
      Text(verbatim: query)
    } icon: {
      Image(systemName: "clock")
    }
  }

  private func resultButton(_ show: ShowPreview, query: String) -> some View {
    ShowListItem.Button(
      action: {
        self.recentSearches.record(query)
        self.appNavigationPath.wrappedValue.append(.show(id: show.id, title: show.title))
      },
      imageURL: show.posterURL,
      smallImageURL: show.smallPosterURL,
      primaryTitle: show.title.preferredTitle(using: self.titleLanguages),
      secondaryTitle: show.title.secondaryTitle(using: self.titleLanguages),
    ) {
      if let score = show.myAnimeListScore {
        let formattedScore = ShowScoreFormatter.string(for: score)

        Label(formattedScore, image: "MyAnimeList")
          .labelStyle(.titleAndIcon)
          .labelIconToTitleSpacing(LayoutSpacing.metadataIcon)
          .accessibilityLabel(Text("Оценка MyAnimeList \(formattedScore)"))
      }
      if let kind = show.kind {
        Text(verbatim: kind.cardLabel)
      }
      if let season = show.airingSeason {
        Text(verbatim: season.cardLabel)
      }
    }
    .foregroundStyle(.primary)
  }

  // MARK: Functions

  private func search(_ request: Request) async {
    guard !Task.isCancelled else { return }
    guard !request.query.isEmpty else {
      self.results = nil
      return
    }

    if let results = self.results, results.request == request {
      guard case .loading = results.pages.state else { return }
    }

    let results = Results(request: request)
    self.results = results

    try? await Task.sleep(for: .milliseconds(300))
    await results.pages.reload(from: 0) { offset in
      try await self.loadPage(for: request, offset: offset)
    }
  }

  private func loadPage(for request: Request, offset: Int) async throws -> (items: [ShowPreview], nextCursor: Int?) {
    let page = try await self.catalogService.search(query: request.query, baseURL: request.baseURL, offset: offset)
    return (page.shows, page.nextOffset)
  }
}
