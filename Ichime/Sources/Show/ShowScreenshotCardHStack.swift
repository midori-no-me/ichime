import SwiftUI

struct ShowScreenshotCardHStack<InputData: Hashable, Content: View>: View {
  // MARK: Properties

  let cards: [InputData]
  @ViewBuilder let renderCard: (InputData) -> Content

  private var layout = ShowScreenshotCardLayout()

  // MARK: Content Properties

  var body: some View {
    LazyHStack(alignment: .top, spacing: self.layout.spacing) {
      ForEach(self.cards, id: \.self) { card in
        self.sizedCard(self.renderCard(card))
          #if os(tvOS)
            .buttonStyle(.borderless)
          #else
            .buttonStyle(.plain)
          #endif
      }
    }
  }

  // MARK: Content Methods

  private func sizedCard(_ card: some View) -> some View {
    card.containerRelativeFrame(.horizontal, count: self.layout.columnCount, span: 1, spacing: self.layout.spacing)
  }
}
