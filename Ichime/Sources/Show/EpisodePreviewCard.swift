import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct EpisodePreviewCard: View {
  // MARK: Properties

  let episode: Show.Episode

  // MARK: Content Properties

  var body: some View {
    NavigationLink {
      EpisodeDetailView(episodeID: self.episode.id)
    } label: {
      EpisodeCard(number: self.episode.number, label: self.episode.label, uploadedAt: self.episode.uploadedAt)
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
  }
}
