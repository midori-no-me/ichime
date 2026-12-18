import Foundation
import IchimeLibrary
import OrderedCollections
import SwiftUI

struct CurrentlyWatchingSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let service: CurrentlyWatchingService

  // MARK: Content Properties

  var body: some View {
    CurrentlyWatchingContent(service: self.service)
      .id(self.websiteBaseURLs.anime365)
  }
}

private struct CurrentlyWatchingContent: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded(episodes: OrderedSet<Episode>, nextOffset: Int?)
    case failed(any Error)
  }

  // MARK: SwiftUI Properties

  @State private var state: LoadState = .loading
  @State private var loadAttempt = 0
  #if os(tvOS)
    @State private var isLoadingMore = false
  #endif

  // MARK: Properties

  let service: CurrentlyWatchingService

  private let title: LocalizedStringKey = "Серии к просмотру"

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
          case .loaded(let episodes, _):
            ShowCardHStack(cards: episodes.elements, loadMore: self.loadMoreAction) { episode in
              NavigationLink {
                Text("\(episode.id)")
              } label: {
                ShowCard(
                  imageURL: episode.posterURL,
                  topChips: [],
                  bottomChips: [episode.label],
                  label: ShowTitleView(title: episode.showTitle),
                )
              }
            }
          case .failed:
            self.placeholders.opacity(0)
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
              description: Text("Похоже, вы всё посмотрели.")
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
      SectionHeader(self.title)
    #else
      SectionHeader.Link(self.title) {
        Text("Здесь будет список серий к просмотру")
          .navigationTitle(self.title)
      }
    #endif
  }

  private var placeholders: some View {
    ShowCardHStack(cards: [Episode](), loadMore: nil, showsPlaceholders: true) { _ in
      ShowCard.placeholder
    }
  }

  // MARK: Functions

  private func loadFirstPage() async {
    guard case .loading = self.state else { return }

    do {
      let page = try await self.service.loadPage()

      withAnimation {
        self.state = .loaded(episodes: OrderedSet(page.episodes), nextOffset: page.nextOffset)
      }
    }
    catch {
      withAnimation {
        self.state = .failed(error)
      }
    }
  }

  #if os(tvOS)
    private func loadMore() async {
      guard case .loaded(let episodes, .some(let offset)) = self.state,
        !self.isLoadingMore
      else { return }

      self.isLoadingMore = true
      defer { self.isLoadingMore = false }

      var nextOffset: Int? = offset
      var updatedEpisodes = episodes

      while let offset = nextOffset {
        guard let page = try? await self.service.loadPage(offset: offset) else { return }

        updatedEpisodes.formUnion(page.episodes)
        nextOffset = page.nextOffset

        if updatedEpisodes.count > episodes.count || nextOffset == nil {
          withAnimation {
            self.state = .loaded(episodes: updatedEpisodes, nextOffset: nextOffset)
          }
          return
        }
      }
    }
  #endif
}
