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
    LazyHStack(alignment: .top, spacing: 12) {
      self.cardViews
    }
  }

  private var cardViews: some View {
    ForEach(self.cards, id: \.self) { card in
      self.renderCard(card)
        .containerRelativeFrame(
          .horizontal,
          count: self.itemsCount,
          span: 1,
          spacing: 12
        )
        .task {
          if let loadMore, self.cards.last == card {
            await loadMore()
          }
        }
    }
  }
}

struct ShowCardType: Identifiable, Hashable {
  let id: Int
  let imageURL: URL?
  let topChips: [String]
  let bottomChips: [String]
  let label: String
}

#Preview {
  let cards: [ShowCardType] = [
    .init(
      id: 38695,
      imageURL: URL(string: "https://smotret-anime.app/posters/38695.19793837204.jpg")!,
      topChips: ["9.32"],
      bottomChips: ["Фильм", "Лето 2025"],
      label: "Mezametara Saikyou Soubi to Uchuusenmochi Datta node, Ikkodate Mezashite Youhei toshite Jiyuu ni Ikitai",
    ),
    .init(
      id: 43887,
      imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
      topChips: ["9.32"],
      bottomChips: ["Фильм", "Лето 2025"],
      label: "Fool Night",
    ),
    .init(
      id: 37484,
      imageURL: URL(string: "https://smotret-anime.app/posters/37484.7695567764.jpg")!,
      topChips: ["9.32"],
      bottomChips: ["Фильм", "Лето 2025"],
      label: "Romelia Senki",
    ),
    .init(
      id: 39195,
      imageURL: URL(string: "https://smotret-anime.app/posters/39195.3589070494.jpg")!,
      topChips: ["9.32"],
      bottomChips: ["Фильм", "Лето 2025"],
      label: "Ao no Hako Season 2",
    ),
  ]

  NavigationStack {
    ScrollView(.vertical) {
      ScrollView(.horizontal) {
        ShowCardHStack(
          cards: cards,
          loadMore: {}
        ) { card in
          ShowCard(
            imageURL: card.imageURL,
            topChips: card.topChips,
            bottomChips: card.bottomChips,
            label: card.label,
          )
        }
        .padding()
      }
      .scrollIndicators(.hidden)
    }
  }
}
