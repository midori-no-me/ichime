import SwiftUI

struct EpisodeCardHStack<InputData: Hashable, Content: View>: View {
  // MARK: Properties

  let cards: [InputData]
  @ViewBuilder let renderCard: (InputData) -> Content

  private var layout = EpisodeCardLayout()

  // MARK: Content Properties

  var body: some View {
    LazyHStack(alignment: .top, spacing: self.layout.spacing) {
      ForEach(self.cards, id: \.self) { card in
        self.renderCard(card)
          .containerRelativeFrame(.horizontal, count: self.layout.columnCount, span: 1, spacing: self.layout.spacing)
      }
    }
  }
}
