import SwiftUI

struct ShowCardHStack<InputData: Hashable & Equatable, Content: View>: View {
  // MARK: SwiftUI Properties

  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
  #endif

  // MARK: Properties

  let cards: [InputData]
  let loadMore: (() async -> Void)?
  var showsPlaceholders = false
  @ViewBuilder let renderCard: (InputData) -> Content

  #if os(tvOS)
    private let spacing: CGFloat = 64
  #else
    private let spacing: CGFloat = 12
  #endif

  // MARK: Computed Properties

  private var itemsCount: Int {
    #if os(tvOS)
      return 5
    #else
      if self.horizontalSizeClass == .regular {
        if self.verticalSizeClass == .compact {
          return 4
        }

        if self.verticalSizeClass == .regular {
          return 7
        }
      }
      else if self.horizontalSizeClass == .compact {
        if self.verticalSizeClass == .compact {
          return 4
        }

        if self.verticalSizeClass == .regular {
          return 3
        }
      }

      return 2
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    if self.showsPlaceholders {
      HStack(alignment: .top, spacing: self.spacing) {
        ForEach(0..<self.itemsCount, id: \.self) { _ in
          self.sizedCard(ShowCard.placeholder)
        }
      }
    }
    else if self.loadMore == nil {
      HStack(alignment: .top, spacing: self.spacing) {
        self.cardViews
      }
    }
    else {
      LazyHStack(alignment: .top, spacing: self.spacing) {
        self.cardViews
      }
    }
  }

  private var cardViews: some View {
    ForEach(self.cards, id: \.self) { card in
      self.sizedCard(self.renderCard(card))
        #if os(tvOS)
          .buttonStyle(.borderless)
        #else
          .buttonStyle(.plain)
        #endif
        .task {
          if let loadMore, self.cards.last == card {
            await loadMore()
          }
        }
    }
  }

  // MARK: Content Methods

  private func sizedCard(_ card: some View) -> some View {
    card.containerRelativeFrame(.horizontal, count: self.itemsCount, span: 1, spacing: self.spacing)
  }
}

#Preview {
  let cards: [ShowCard<Text>] = [
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/35594.18010109794.jpg")!,
      topChips: ["9.05"],
      bottomChips: ["Фильм", "Осень 2025"],
      label: "Chainsaw Man Movie: Reze-hen",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/38695.19793837204.jpg")!,
      topChips: ["6.80"],
      bottomChips: ["Осень 2026"],
      label: "Mezametara Saikyou Soubi to Uchuusenmochi Datta node, Ikkodate Mezashite Youhei toshite Jiyuu ni Ikitai",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
      topChips: ["8.35"],
      bottomChips: ["ONA", "Осень 2026"],
      label: "Fool Night",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/37484.7695567764.jpg")!,
      topChips: ["7.40"],
      bottomChips: ["Осень 2026"],
      label: "Romelia Senki",
    ),
  ]

  NavigationStack {
    ScrollView(.vertical) {
      ScrollView(.horizontal) {
        ShowCardHStack(cards: Array(cards.indices), loadMore: nil) { index in
          Button {
          } label: {
            cards[index]
          }
        }
        .padding()
      }
      .scrollIndicators(.hidden)
    }
  }
}
