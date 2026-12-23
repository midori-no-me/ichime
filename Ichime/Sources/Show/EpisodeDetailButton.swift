import IchimeCore
import IchimeShow
import IchimeShowEpisode
import SwiftUI

struct EpisodeDetailButton<Label: View>: View {
  // MARK: Nested Types

  private struct Presentation: Identifiable {
    let id: Int
  }

  // MARK: SwiftUI Properties

  @State private var presentation: Presentation?

  // MARK: Properties

  let episodeID: Int
  let episodeLabel: String
  let showTitle: ShowTitle
  let website: Website
  let episodeTranslationService: EpisodeTranslationService
  @ViewBuilder let label: () -> Label

  // MARK: Content Properties

  var body: some View {
    Button {
      withAnimation {
        self.presentation = Presentation(id: self.episodeID)
      }
    } label: {
      self.label()
    }
    .adaptiveSheet(item: self.$presentation) { presentation in
      NavigationStack {
        EpisodeDetailView(
          episodeID: presentation.id,
          episodeLabel: self.episodeLabel,
          showTitle: self.showTitle,
          website: self.website,
          episodeTranslationService: self.episodeTranslationService,
        )
      }
      .modifier(
        WatchedConfirmationAlert(
          source: .live,
          website: self.website,
          episodeTranslationService: self.episodeTranslationService,
        )
      )
    }
  }
}
