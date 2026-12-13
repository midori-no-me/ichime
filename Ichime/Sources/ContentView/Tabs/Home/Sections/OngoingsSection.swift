import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import OrderedCollections
import SwiftUI

struct OngoingsSection: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded(shows: OrderedSet<ShowPreview>, nextOffset: Int?)
    case failed(any Error)
  }

  // MARK: SwiftUI Properties

  @State private var state: LoadState = .loading
  @State private var loadAttempt = 0
  @State private var currentSeason = AiringSeason.current()
  #if os(tvOS)
    @State private var isLoadingMore = false
  #endif

  // MARK: Properties

  let baseURL: URL
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let preferredTitleLanguage: PreferredTitleLanguage

  private let title: LocalizedStringKey = "Онгоинги"

  // MARK: Computed Properties

  private var loadMoreAction: (() async -> Void)? {
    #if os(tvOS)
      return { await self.loadMore() }
    #else
      return nil
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    VStack {
      self.header

      ScrollView(.horizontal) {
        switch self.state {
        case .loading:
          self.placeholders
        case .loaded(let shows, _) where !shows.isEmpty:
          ShowCardHStack(cards: shows.elements, loadMore: self.loadMoreAction) { show in
            NavigationLink {
              ShowDetailView(
                service: self.showDetailsService,
                showID: show.id,
                title: show.title,
                website: .anime365,
                baseURL: self.baseURL,
                preferredTitleLanguage: self.preferredTitleLanguage,
              )
            } label: {
              ShowCard(
                imageURL: show.posterURL,
                topChips: show.myAnimeListScore.map { [ShowScoreFormatter.string(for: $0)] } ?? [],
                bottomChips: self.bottomChips(for: show),
                label: ShowTitleView(
                  title: show.title,
                  preferredTitleLanguage: self.preferredTitleLanguage,
                ),
              )
              .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
          }
        case .loaded, .failed:
          self.placeholders.hidden()
        }
      }
      .scrollIndicators(.hidden)
      .overlay {
        switch self.state {
        case .loaded(let shows, _) where shows.isEmpty:
          CompactContentUnavailableView("Пусто", systemImage: "rectangle.portrait.on.rectangle.portrait.angled", description: Text("Ничего не нашлось."))
        case .failed(let error):
          CompactContentUnavailableView(error) {
            Button("Обновить") {
              self.state = .loading
              self.loadAttempt += 1
            }
          }
        default: EmptyView()
        }
      }
    }
    .task(id: self.loadAttempt) {
      await self.loadFirstPage()
    }
  }

  private var header: some View {
    #if os(tvOS)
      SectionHeader(title: self.title, showsChevron: false)
    #else
      NavigationLink {
        Text("Здесь будет список онгоингов")
          .navigationTitle(self.title)
      } label: {
        SectionHeader(title: self.title)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
    #endif
  }

  private var placeholders: some View {
    ShowCardHStack(cards: [ShowPreview](), loadMore: nil, showsPlaceholders: true) { _ in
      ShowCard.placeholder
    }
  }

  // MARK: Functions

  private func bottomChips(for show: ShowPreview) -> [String] {
    var chips: [String] = []

    if let kind = show.kind, kind != .tv {
      chips.append(kind.cardLabel)
    }

    if let season = show.airingSeason, season != self.currentSeason {
      chips.append(season.cardLabel)
    }

    return chips
  }

  private func loadFirstPage() async {
    guard case .loading = self.state else { return }

    do {
      self.currentSeason = .current()
      let page = try await self.service.loadOngoings(baseURL: self.baseURL, currentSeason: self.currentSeason)
      try Task.checkCancellation()
      withAnimation {
        self.state = .loaded(shows: OrderedSet(page.shows), nextOffset: page.nextOffset)
      }
    }
    catch {
      guard !Task.isCancelled else { return }
      withAnimation {
        self.state = .failed(error)
      }
    }
  }

  #if os(tvOS)
    private func loadMore() async {
      guard case .loaded(let shows, .some(let offset)) = self.state,
        !self.isLoadingMore
      else { return }

      self.isLoadingMore = true
      defer { self.isLoadingMore = false }

      var nextOffset: Int? = offset
      var updatedShows = shows

      while let offset = nextOffset {
        guard let page = try? await self.service.loadOngoings(
          baseURL: self.baseURL,
          offset: offset,
          currentSeason: self.currentSeason,
        ),
          !Task.isCancelled
        else { return }

        updatedShows.formUnion(page.shows)
        nextOffset = page.nextOffset

        if updatedShows.count > shows.count || nextOffset == nil {
          withAnimation {
            self.state = .loaded(shows: updatedShows, nextOffset: nextOffset)
          }
          return
        }
      }
    }
  #endif
}
