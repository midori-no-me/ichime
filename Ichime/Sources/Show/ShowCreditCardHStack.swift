import SwiftUI

struct ShowCreditCardHStack<InputData: Identifiable, Content: View>: View {
  // MARK: Properties

  let cards: [InputData]
  @ViewBuilder let renderCard: (InputData) -> Content

  private var layout = ShowCreditCardLayout()

  // MARK: Content Properties

  var body: some View {
    LazyHStack(alignment: .top, spacing: self.layout.spacing) {
      ForEach(self.cards) { card in
        self.renderCard(card)
          .containerRelativeFrame(.horizontal, count: self.layout.columnCount, span: 1, spacing: self.layout.spacing)
      }
    }
  }
}
