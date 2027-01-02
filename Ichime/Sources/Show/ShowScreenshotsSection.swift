import IchimeShowDetails
import SwiftUI

struct ShowScreenshotsSection: View {
  // MARK: Properties

  let screenshots: [ShowDetails.Screenshot]
  let onSelect: @MainActor @Sendable (Int) -> Void

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: SectionHeader("Скриншоты")) {
        ScrollView(.horizontal) {
          ShowScreenshotCardHStack(cards: Array(self.screenshots.indices)) { index in
            let screenshot = self.screenshots[index]

            ScreenshotCard.Button(
              action: { self.onSelect(index) },
              imageURL: screenshot.originalURL,
              previewURL: screenshot.previewURL,
              accessibilityLabel: Text("Скриншот \(index + 1)"),
            )
          }
        }
        .scrollIndicators(.hidden)
        #if os(tvOS)
          .scrollClipDisabled()
        #endif
      }
    }
    #if os(tvOS)
      .focusSection()
    #endif
  }
}
