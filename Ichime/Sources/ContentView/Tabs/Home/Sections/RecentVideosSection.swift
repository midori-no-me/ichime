import IchimeCore
import IchimeSettings
import IchimeShowEpisode
import SwiftUI

struct RecentVideosSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.activeEpisodeTranslationTypes) private var activeEpisodeTranslationTypes

  // MARK: Properties

  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.hentai365
    let activeTypes = self.activeEpisodeTranslationTypes[.hentai365] ?? EpisodeTranslationType.allCases

    PaginatedShowCardSection(
      title: "Новые видео",
      emptyDescription: "Новых видео пока нет.",
      gridScreen: .recentVideos(website: .hentai365),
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
      EpisodeDetailButton(
        episodeID: video.episodeID,
        episodeLabel: video.episodeLabel,
        showTitle: video.showTitle,
        website: .hentai365,
        episodeTranslationService: self.episodeTranslationService,
      ) {
        ShowCard(
          imageURL: video.posterURL,
          topChips: [],
          bottomChips: [video.translation.author, video.episodeTitle],
          label: ShowTitleView(title: video.showTitle),
        )
      }
      #if os(tvOS)
        .buttonStyle(.borderless)
      #else
        .buttonStyle(.plain)
      #endif
    }
    .id(Set(activeTypes))
    .id(baseURL)
  }
}
