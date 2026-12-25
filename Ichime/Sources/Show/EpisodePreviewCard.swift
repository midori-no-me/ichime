import IchimeCore
import IchimeShow
import SwiftUI

struct EpisodePreviewCard: View {
  // MARK: Properties

  let episode: Show.Episode
  let showTitle: ShowTitle
  let website: Website

  // MARK: Content Properties

  var body: some View {
    EpisodeDetailButton(
      episodeID: self.episode.id,
      episodeLabel: self.episode.label,
      showTitle: self.showTitle,
      website: self.website,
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
