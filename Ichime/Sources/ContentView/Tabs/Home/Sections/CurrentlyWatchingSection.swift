import IchimeLibrary
import IchimeSettings
import IchimeShowEpisode
import SwiftUI

struct CurrentlyWatchingSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(PendingWatchedConfirmationRepository.self) private var pendingWatchedConfirmationRepository
  @State private var presentedEpisode: IchimeLibrary.Episode?

  // MARK: Properties

  let service: CurrentlyWatchingService
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    PaginatedShowCardSection(
      title: "Серии к просмотру",
      emptyDescription: "Похоже, вы всё посмотрели.",
      gridScreen: .currentlyWatchingShows(website: .anime365),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadPage(offset: offset)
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
        website: .anime365,
        episodeTranslationService: self.episodeTranslationService,
      )
    }
  }
}
