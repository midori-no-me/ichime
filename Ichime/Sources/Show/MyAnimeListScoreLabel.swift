import IchimeShow
import SwiftUI

struct MyAnimeListScoreLabel: View {
  // MARK: Properties

  let score: Double

  // MARK: Content Properties

  var body: some View {
    let formattedScore = ShowScoreFormatter.string(for: self.score)

    Label(formattedScore, image: .myAnimeList)
      .accessibilityLabel(Text("Оценка MyAnimeList \(formattedScore)"))
  }
}
