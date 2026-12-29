import SwiftUI

struct MyListScoreLabel: View {
  // MARK: Properties

  let score: Int
  let iconSpacing: CGFloat

  // MARK: Content Properties

  var body: some View {
    Label(self.score.formatted(), systemImage: "star.fill")
      .labelStyle(.titleAndIcon)
      .labelIconToTitleSpacing(self.iconSpacing)
      .foregroundStyle(.secondary)
      .accessibilityLabel(Text("Оценка \(self.score)"))
  }
}
