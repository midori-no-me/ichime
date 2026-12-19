import SwiftUI

struct EpisodeDetailView: View {
  // MARK: Properties

  let episodeID: Int

  // MARK: Content Properties

  var body: some View {
    Text(self.episodeID, format: .number.grouping(.never))

    Button("Noop") {}
  }
}
