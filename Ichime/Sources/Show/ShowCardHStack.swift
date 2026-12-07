import SwiftUI

struct ShowCardHStack<InputData: Hashable & Equatable, Content: View>: View {
  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
  #endif

  // MARK: Properties

  let cards: [InputData]
  let loadMore: (() async -> Void)?
  @ViewBuilder let renderCard: (InputData) -> Content

  private let spacing: CGFloat = 12

  private var itemsCount: Int {
    #if os(tvOS)
      return 6
    #else
      if horizontalSizeClass == .regular {
        if verticalSizeClass == .compact {
          return 4
        }

        if verticalSizeClass == .regular {
          return 7
        }
      }
      else if horizontalSizeClass == .compact {
        if verticalSizeClass == .compact {
          return 4
        }

        if verticalSizeClass == .regular {
          return 3
        }
      }

      return 2
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    if loadMore == nil {
      HStack(alignment: .top, spacing: self.spacing) {
        self.cardViews
      }
    } else {
      LazyHStack(alignment: .top, spacing: self.spacing) {
        self.cardViews
      }
    }
  }

  private var cardViews: some View {
    ForEach(self.cards, id: \.self) { card in
      self.renderCard(card)
        .containerRelativeFrame(
          .horizontal,
          count: self.itemsCount,
          span: 1,
          spacing: self.spacing
        )
        .task {
          if let loadMore, self.cards.last == card {
            await loadMore()
          }
        }
    }
  }
}

#Preview {
  let cards: [ShowCard] = [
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
          cards[index]
        }
        .padding()
      }
      .scrollIndicators(.hidden)
    }
  }
}
