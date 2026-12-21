import IchimeCore
import IchimeShow
import IchimeShowEpisode
import SwiftUI

struct EpisodeCardsSection: View {
  // MARK: Properties

  let episodes: [Show.Episode]
  let title: ShowTitle
  let website: Website
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: self.header) {
        ScrollView(.horizontal) {
          EpisodeCardHStack(cards: self.episodes) { episode in
            EpisodePreviewCard(
              episode: episode,
              showTitle: self.title,
              website: self.website,
              episodeTranslationService: self.episodeTranslationService,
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

  @ViewBuilder
  private var header: some View {
    #if os(tvOS)
      SectionHeader("Эпизоды")
    #else
      SectionHeader.Link("Эпизоды") {
        EpisodeListView(
          episodes: self.episodes,
          title: self.title,
          website: self.website,
          episodeTranslationService: self.episodeTranslationService,
        )
      }
    #endif
  }
}
