import IchimeAnalytics
import SwiftUI

struct PaginatedShowCardGrid<Item: Hashable & Sendable, Cursor, Card: View>: View {
  // MARK: SwiftUI Properties

  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @State private var pages = ShowCardPages<Item, Cursor>()

  // MARK: Properties

  let title: LocalizedStringKey
  let emptyDescription: LocalizedStringKey
  let screen: Screen
  let initialCursor: Cursor
  let loadPage: ShowCardPages<Item, Cursor>.LoadPage
  @ViewBuilder let renderCard: (Item) -> Card

  private var layout = ShowCardLayout()

  // MARK: Lifecycle

  init(configuration: PaginatedShowCardConfiguration<Item, Cursor, Card>) {
    self.title = configuration.title
    self.emptyDescription = configuration.emptyDescription
    self.screen = configuration.screen
    self.initialCursor = configuration.initialCursor
    self.loadPage = configuration.loadPage
    self.renderCard = configuration.renderCard
  }

  // MARK: Content Properties

  var body: some View {
    ScrollView(.vertical) {
      if case .loaded(let items, _) = self.pages.state, !items.isEmpty {
        #if os(tvOS)
          self.sectionGrid(items.elements)
        #else
          self.grid(items.elements)
            .horizontalSafeAreaPadding()
            .safeAreaPadding(.bottom)
        #endif
      }
      else {
        Color.clear
      }
    }
    #if os(tvOS)
      .scrollClipDisabled()
    #endif
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .onAppear {
      self.reportAnalyticsEvent(.screenView(self.screen))
    }
    .overlay {
      self.status
    }
    #if !os(tvOS)
      .navigationTitle(self.title)
    #endif
    .refreshable {
      await self.reload()
    }
    .task {
      if case .loading = self.pages.state {
        await self.reload()
      }
    }
  }

  @ViewBuilder
  private var status: some View {
    switch self.pages.state {
    case .loading:
      ProgressView()
        #if os(tvOS)
          .focusable()
        #endif
    case .failed(let error):
      ErrorContentUnavailableView(error) {
        Button("Обновить", action: self.retry)
      }
    case .loaded(let items, _) where items.isEmpty:
      ContentUnavailableView(
        "Пусто",
        systemImage: "rectangle.portrait.on.rectangle.portrait.angled",
        description: Text(self.emptyDescription),
      )
      .allowsHitTesting(false)
    case .loaded:
      EmptyView()
    }
  }

  // MARK: Content Methods

  #if os(tvOS)
    private func sectionGrid(_ items: [Item]) -> some View {
      VStack(alignment: .leading) {
        Section(header: SectionHeader(self.title)) {
          self.grid(items)
        }
      }
    }
  #endif

  private func grid(_ items: [Item]) -> some View {
    let column = GridItem(.flexible(minimum: 0), spacing: self.layout.spacing, alignment: .top)
    let columns = Array(repeating: column, count: self.layout.columnCount)

    return LazyVGrid(columns: columns, spacing: self.layout.spacing) {
      ForEach(items, id: \.self) { item in
        let isLast = item == items.last

        self.renderCard(item)
          #if os(tvOS)
            .buttonStyle(.borderless)
          #else
            .buttonStyle(.plain)
          #endif
          .task(id: isLast) {
            if isLast {
              await self.loadMore()
            }
          }
      }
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

  private func loadMore() async {
    await self.pages.loadMore(using: self.loadPage)
  }
}
