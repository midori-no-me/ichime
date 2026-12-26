import IchimeLibrary
import IchimeSettings
import SwiftUI

struct CurrentlyWatchingSection: View {
  var body: some View {
    CurrentlyWatchingFeed { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .currentlyWatching)
    }
  }
}

struct CurrentlyWatchingFeed<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(.pendingWatchedConfirmationRepository) private var pendingWatchedConfirmationRepository
  @Environment(CurrentlyWatchingService.self) private var currentlyWatchingService

  @State private var presentedEpisode: IchimeLibrary.Episode?

  // MARK: Properties

  @ViewBuilder let content:
    (PaginatedShowCardConfiguration<IchimeLibrary.Episode, Int, CurrentlyWatchingCard>) -> Content

  // MARK: Content Properties

  var body: some View {
    let configuration = PaginatedShowCardConfiguration(
      title: "Серии к просмотру",
      emptyDescription: "Похоже, вы всё посмотрели.",
      screen: .currentlyWatchingShows(website: .anime365),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.currentlyWatchingService.loadPage(offset: offset)
        return (page.episodes, page.nextOffset)
      },
    ) { episode in
      CurrentlyWatchingCard(episode: episode) {
        withAnimation {
          self.presentedEpisode = episode
        }
      }
    }

    return self.content(configuration)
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

struct CurrentlyWatchingCard: View {
  // MARK: Properties

  let episode: IchimeLibrary.Episode
  let onSelect: () -> Void

  // MARK: Content Properties

  var body: some View {
    let card = ShowCard(
      imageURL: self.episode.posterURL,
      smallImageURL: self.episode.posterURL,
      topChip: nil,
      bottomMetadata: [self.episode.label],
      label: ShowTitleView(title: self.episode.showTitle),
    )

    Button {
      self.onSelect()
    } label: {
      card
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
    .showCardContextMenu(preview: card) {
      ShowDetailsMenuButton(showID: self.episode.showID, title: self.episode.showTitle)
      Button(self.episode.label, action: self.onSelect)
    }
  }
}
