import IchimeLibrary
import IchimeSettings
import SwiftUI

struct CurrentlyWatchingSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(.pendingWatchedConfirmationRepository) private var pendingWatchedConfirmationRepository
  @Environment(CurrentlyWatchingService.self) private var currentlyWatchingService

  @State private var presentedEpisode: IchimeLibrary.Episode?

  // MARK: Properties

  var showsGrid = false

  // MARK: Content Properties

  var body: some View {
    PaginatedShowCardSection(
      title: "Серии к просмотру",
      emptyDescription: "Похоже, вы всё посмотрели.",
      route: .currentlyWatching,
      gridScreen: .currentlyWatchingShows(website: .anime365),
      showsGrid: self.showsGrid,
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.currentlyWatchingService.loadPage(offset: offset)
        return (page.episodes, page.nextOffset)
      },
    ) { episode in
      Button {
        withAnimation {
          self.presentedEpisode = episode
        }
      } label: {
        ShowCard(
          imageURL: episode.posterURL,
          topChips: [],
          bottomChips: [episode.label],
          label: ShowTitleView(title: episode.showTitle),
        )
      }
      #if os(tvOS)
        .buttonStyle(.borderless)
      #else
        .buttonStyle(.plain)
      #endif
    }
    .id(self.websiteBaseURLs.anime365)
    .id(self.pendingWatchedConfirmationRepository.watchProgressRevision)
    .adaptiveSheet(item: self.$presentedEpisode) { episode in
      EpisodeDetailSheet(
        episodeID: episode.id,
        episodeLabel: episode.label,
        showTitle: episode.showTitle,
      )
    }
  }
}
