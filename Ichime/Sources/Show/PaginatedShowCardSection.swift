import OrderedCollections
import SwiftUI

struct PaginatedShowCardSection<Item: Hashable, Cursor, Card: View, HeaderDestination: View>: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded(items: OrderedSet<Item>, nextCursor: Cursor?)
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
  let emptyDescription: LocalizedStringKey
  let initialCursor: Cursor
  let loadPage: @MainActor (Cursor) async throws -> (items: [Item], nextCursor: Cursor?)
  @ViewBuilder let renderCard: (Item) -> Card
  @ViewBuilder let headerDestination: () -> HeaderDestination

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
          case .loaded(let items, _) where !items.isEmpty:
            ShowCardHStack(cards: items.elements, loadMore: self.loadMoreAction, renderCard: self.renderCard)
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
          case .loaded(let items, _) where items.isEmpty:
            CompactContentUnavailableView(
              "Пусто",
              systemImage: "rectangle.portrait.on.rectangle.portrait.angled",
              description: Text(self.emptyDescription),
            )
          case .failed(let error):
            CompactContentUnavailableView(error) {
              Button("Обновить", action: self.retry)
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
        self.headerDestination()
          .navigationTitle(self.title)
      }
    #endif
  }

  private var placeholders: some View {
    ShowCardHStack(cards: [Item](), loadMore: nil, showsPlaceholders: true) { _ in
      ShowCard.placeholder
    }
  }

  // MARK: Functions

  private func retry() {
    self.state = .loading
    self.loadAttempt += 1
  }

  private func loadFirstPage() async {
    guard case .loading = self.state else { return }

    do {
      let page = try await self.loadPage(self.initialCursor)
      try Task.checkCancellation()
      withAnimation {
        self.state = .loaded(items: OrderedSet(page.items), nextCursor: page.nextCursor)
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
      guard case .loaded(let items, .some(let cursor)) = self.state,
        !self.isLoadingMore
      else { return }

      self.isLoadingMore = true
      defer { self.isLoadingMore = false }

      var nextCursor: Cursor? = cursor
      var updatedItems = items

      while let cursor = nextCursor {
        guard let page = try? await self.loadPage(cursor),
          !Task.isCancelled
        else { return }

        updatedItems.formUnion(page.items)
        nextCursor = page.nextCursor

        if updatedItems.count > items.count || nextCursor == nil {
          withAnimation {
            self.state = .loaded(items: updatedItems, nextCursor: nextCursor)
          }
          return
        }
      }
    }
  #endif
}
