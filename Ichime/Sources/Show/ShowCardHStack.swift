import SwiftUI

struct ShowCardHStack<InputData: Hashable & Equatable, Content: View>: View {
  // MARK: Properties

  let cards: [InputData]
  let loadMore: (() async -> Void)?
  @ViewBuilder let renderCard: (InputData) -> Content

  private var layout = ShowCardLayout()

  // MARK: Content Properties

  var body: some View {
    if self.loadMore == nil {
      HStack(alignment: .top, spacing: self.layout.spacing) {
        self.cardViews
      }
    }
    else {
      LazyHStack(alignment: .top, spacing: self.layout.spacing) {
        self.cardViews
      }
    }
  }

  private var cardViews: some View {
    ForEach(self.cards, id: \.self) { card in
      let isLast = self.cards.last == card

      self.sizedCard(self.renderCard(card))
        .task(id: isLast) {
          if isLast, let loadMore {
            await loadMore()
          }
        }
    }
  }

  // MARK: Content Methods

  private func sizedCard(_ card: some View) -> some View {
    card.containerRelativeFrame(.horizontal, count: self.layout.columnCount, span: 1, spacing: self.layout.spacing)
  }
}

#Preview {
  let cards: [ShowCard.Button] = [
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/35594.18010109794.jpg")!,
      topChip: "9.05",
      bottomMetadata: ["Фильм", "Осень 2025"],
      title: "Chainsaw Man Movie: Reze-hen",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/38695.19793837204.jpg")!,
      topChip: "6.80",
      bottomMetadata: ["Осень 2026"],
      title: "Mezametara Saikyou Soubi to Uchuusenmochi Datta node, Ikkodate Mezashite Youhei toshite Jiyuu ni Ikitai",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
      topChip: "8.35",
      bottomMetadata: ["ONA", "Осень 2026"],
      title: "Fool Night",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/37484.7695567764.jpg")!,
      topChip: "7.40",
      bottomMetadata: ["Осень 2026"],
      title: "Romelia Senki",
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
  .imageQualityPreferenceOverride(.always)
}
