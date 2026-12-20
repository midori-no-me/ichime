import SwiftUI

struct PaginatedShowCardSection<Item: Hashable & Sendable, Cursor, Card: View>: View {
  // MARK: SwiftUI Properties

  @State private var pages = ShowCardPages<Item, Cursor>()

  // MARK: Properties

  let title: LocalizedStringKey
  let emptyDescription: LocalizedStringKey
  let initialCursor: Cursor
  let loadPage: ShowCardPages<Item, Cursor>.LoadPage
  @ViewBuilder let renderCard: (Item) -> Card

  // MARK: Computed Properties

  private var loadMoreAction: (() async -> Void)? {
    #if os(tvOS)
      return { await self.pages.loadMore(using: self.loadPage) }
    #else
      return nil
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: self.header) {
        ScrollView(.horizontal) {
          switch self.pages.state {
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
          switch self.pages.state {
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
    .task {
      if case .loading = self.pages.state {
        await self.reload()
      }
    }
  }

  private var header: some View {
    #if os(tvOS)
      SectionHeader(self.title)
    #else
      SectionHeader.Link(self.title) {
        PaginatedShowCardGrid(
          title: self.title,
          emptyDescription: self.emptyDescription,
          initialCursor: self.initialCursor,
          loadPage: self.loadPage,
          renderCard: self.renderCard,
        )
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
    Task {
      await self.reload()
    }
  }

  private func reload() async {
    await self.pages.reload(from: self.initialCursor, using: self.loadPage)
  }
}
