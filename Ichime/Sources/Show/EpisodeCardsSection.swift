import IchimeShow
import SwiftUI

struct EpisodeCardsSection: View {
  // MARK: Properties

  let episodes: [Show.Episode]

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: SectionHeader("Эпизоды")) {
        ScrollView(.horizontal) {
          EpisodeCardHStack(cards: self.episodes) { episode in
            EpisodePreviewCard(episode: episode)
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
