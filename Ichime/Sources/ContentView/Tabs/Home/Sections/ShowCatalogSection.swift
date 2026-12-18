import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import OrderedCollections
import SwiftUI

struct ShowCatalogSection: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded(shows: OrderedSet<ShowPreview>, nextOffset: Int?)
    case failed(any Error)
  }

  // MARK: SwiftUI Properties

  @State private var state: LoadState = .loading
  @State private var loadAttempt = 0
  #if os(tvOS)
    @State private var isLoadingMore = false
  #endif

  // MARK: Properties

  let title: LocalizedStringKey
  let website: Website
  let baseURL: URL
  let showDetailsService: ShowDetailsService
  let preferredTitleLanguage: PreferredTitleLanguage
  var showsSeasonOnCards = true
  let loadPage: @MainActor (Int) async throws -> (shows: [ShowPreview], nextOffset: Int?)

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
    VStack(alignment: .leading) {
      Section(header: self.header) {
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
                  website: self.website,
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
              }
            }
          case .loaded, .failed:
            self.placeholders.hidden()
          }
        }
        .scrollIndicators(.hidden)
        #if os(tvOS)
          .scrollClipDisabled()
        #endif
        .overlay {
          switch self.state {
          case .loaded(let shows, _) where shows.isEmpty:
            CompactContentUnavailableView(
              "Пусто",
              systemImage: "rectangle.portrait.on.rectangle.portrait.angled",
              description: Text("Ничего не нашлось.")
            )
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
    }
    .task(id: self.loadAttempt) {
      await self.loadFirstPage()
    }
  }

  private var header: some View {
    #if os(tvOS)
      SectionHeader(title: self.title)
    #else
      NavigationLink {
        Text("Тут будет сетка из карточек")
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

    let hiddenKind: ShowKind =
      switch self.website {
      case .anime365: .tv
      case .hentai365: .ova
      }

    if let kind = show.kind, kind != hiddenKind {
      chips.append(kind.cardLabel)
    }

    if self.showsSeasonOnCards, let season = show.airingSeason {
      chips.append(season.cardLabel)
    }

    return chips
  }

  private func loadFirstPage() async {
    guard case .loading = self.state else { return }

    do {
      let page = try await self.loadPage(0)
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
        guard let page = try? await self.loadPage(offset),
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
