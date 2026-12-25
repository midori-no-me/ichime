import IchimeCore
import IchimeSettings
import IchimeShowEpisode
import SwiftUI

struct RecentVideosSection: View {
  var body: some View {
    RecentVideosFeed { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .recentVideos)
    }
  }
}

struct RecentVideosFeed<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.activeEpisodeTranslationTypes) private var activeEpisodeTranslationTypes
  @Environment(EpisodeTranslationService.self) private var episodeTranslationService

  // MARK: Properties

  @ViewBuilder let content: (PaginatedShowCardConfiguration<RecentEpisodeVideo, Int, RecentVideoCard>) -> Content

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.hentai365
    let activeTypes = self.activeEpisodeTranslationTypes[.hentai365] ?? EpisodeTranslationType.allCases

    let configuration = PaginatedShowCardConfiguration(
      title: "Новые видео",
      emptyDescription: "Новых видео пока нет.",
      screen: .recentVideos(website: .hentai365),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.episodeTranslationService.loadRecentVideos(
          baseURL: baseURL,
          offset: offset,
          activeTypes: activeTypes,
        )
        return (page.videos, page.nextOffset)
      },
    ) { video in
      RecentVideoCard(video: video)
    }

    return self.content(configuration)
      .id(Set(activeTypes))
      .id(baseURL)
  }
}

struct RecentVideoCard: View {
  // MARK: Properties

  let video: RecentEpisodeVideo

  // MARK: Content Properties

  var body: some View {
    EpisodeDetailButton(
      episodeID: self.video.episodeID,
      episodeLabel: self.video.episodeLabel,
      showTitle: self.video.showTitle,
    ) {
      ShowCard(
        imageURL: self.video.posterURL,
        topChips: [],
        bottomChips: [self.video.translation.author, self.video.episodeTitle],
        label: ShowTitleView(title: self.video.showTitle),
      )
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
    .contextMenu {
      if let showID = self.video.showID {
        ShowDetailsMenuButton(showID: showID, title: self.video.showTitle)
      }
    }
  }
}
