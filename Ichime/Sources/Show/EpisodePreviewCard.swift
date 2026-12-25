import IchimeShow
import SwiftUI

struct EpisodePreviewCard: View {
  // MARK: Properties

  let episode: Show.Episode
  let showTitle: ShowTitle

  // MARK: Content Properties

  var body: some View {
    EpisodeDetailButton(
      episodeID: self.episode.id,
      episodeLabel: self.episode.label,
      showTitle: self.showTitle,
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
