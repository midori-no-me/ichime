import IchimeAnalytics
import OrderedCollections
import SwiftUI

struct PaginatedShowCardSection<Item: Hashable & Sendable, Cursor, Card: View>: View {
  // MARK: Nested Types

  private enum Source {
    case paginated(
      initialCursor: Cursor,
      loadPage: ShowCardPages<Item, Cursor>.LoadPage,
      route: AppRoute,
      gridScreen: Screen,
      showsGrid: Bool,
    )
    case singlePage(result: Result<[Item], any Error>?, placeholderCount: Int, retry: () -> Void)
  }

  // MARK: SwiftUI Properties

  @State private var pages = ShowCardPages<Item, Cursor>()

  // MARK: Properties

  let title: LocalizedStringKey
  let emptyDescription: LocalizedStringKey
  let renderCard: (Item) -> Card

  private let source: Source
  private var layout = ShowCardLayout()

  // MARK: Computed Properties

  private var state: ShowCardPages<Item, Cursor>.State {
    switch self.source {
    case .paginated: self.pages.state
    case .singlePage(nil, _, _): .loading
    case .singlePage(.success(let items), _, _): .loaded(items: OrderedSet(items), nextCursor: nil)
    case .singlePage(.failure(let error), _, _): .failed(error)
    }
  }

  private var loadMoreAction: (() async -> Void)? {
    #if os(tvOS)
      guard case .paginated(_, let loadPage, _, _, _) = self.source else { return nil }
      return { await self.pages.loadMore(using: loadPage) }
    #else
      return nil
    #endif
  }

  // MARK: Lifecycle

  init(
    title: LocalizedStringKey,
    emptyDescription: LocalizedStringKey,
    route: AppRoute,
    gridScreen: Screen,
    showsGrid: Bool,
    initialCursor: Cursor,
    loadPage: @escaping ShowCardPages<Item, Cursor>.LoadPage,
    @ViewBuilder renderCard: @escaping (Item) -> Card,
  ) {
    self.title = title
    self.emptyDescription = emptyDescription
    self.source = .paginated(
      initialCursor: initialCursor,
      loadPage: loadPage,
      route: route,
      gridScreen: gridScreen,
      showsGrid: showsGrid,
    )
    self.renderCard = renderCard
  }

  init(
    title: LocalizedStringKey,
    emptyDescription: LocalizedStringKey,
    result: Result<[Item], any Error>?,
    placeholderCount: Int,
    retry: @escaping () -> Void,
    @ViewBuilder renderCard: @escaping (Item) -> Card,
  ) where Cursor == Never {
    self.title = title
    self.emptyDescription = emptyDescription
    self.source = .singlePage(result: result, placeholderCount: placeholderCount, retry: retry)
    self.renderCard = renderCard
  }

  // MARK: Content Properties

  var body: some View {
    if case .paginated(let initialCursor, let loadPage, _, let gridScreen, true) = self.source {
      PaginatedShowCardGrid(
        title: self.title,
        emptyDescription: self.emptyDescription,
        screen: gridScreen,
        initialCursor: initialCursor,
        loadPage: loadPage,
        renderCard: self.renderCard,
      )
    }
    else {
      self.section
    }
  }

  private var section: some View {
    let state = self.state

    return VStack(alignment: .leading) {
      Section(header: self.header) {
        ScrollView(.horizontal) {
          switch state {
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
          switch state {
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
    #if os(tvOS)
      .focusSection()
    #endif
    .task {
      if case .loading = self.pages.state {
        await self.reload()
      }
    }
  }

  @ViewBuilder
  private var header: some View {
    #if os(tvOS)
      SectionHeader(self.title)
    #else
      if case .paginated(_, _, let route, _, _) = self.source {
        SectionHeader.Link(self.title, value: route)
      }
      else {
        SectionHeader(self.title)
      }
    #endif
  }

  private var placeholders: some View {
    let count =
      switch self.source {
      case .paginated: self.layout.columnCount
      case .singlePage(_, let count, _): min(count, self.layout.columnCount)
      }

    return ShowCardHStack(cards: Array(0..<count), loadMore: nil) { _ in
      ShowCard.placeholder
    }
  }

  // MARK: Functions

  private func retry() {
    switch self.source {
    case .paginated:
      Task {
        await self.reload()
      }
    case .singlePage(_, _, let retry):
      retry()
    }
  }

  private func reload() async {
    guard case .paginated(let initialCursor, let loadPage, _, _, _) = self.source else { return }
    await self.pages.reload(from: initialCursor, using: loadPage)
  }
}
