import IchimeCore
import IchimeShow
import IchimeShowEpisode
import SwiftUI

struct EpisodePreviewCard: View {
  // MARK: Properties

  let episode: Show.Episode
  let showTitle: ShowTitle
  let website: Website
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    EpisodeDetailButton(
      episodeID: self.episode.id,
      episodeLabel: self.episode.label,
      showTitle: self.showTitle,
      website: self.website,
      episodeTranslationService: self.episodeTranslationService,
    ) {
      EpisodeCard(episode: self.episode)
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
  }
}
