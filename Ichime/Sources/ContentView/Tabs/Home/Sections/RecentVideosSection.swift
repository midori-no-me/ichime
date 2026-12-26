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
  // MARK: Nested Types

  private enum Sheet: Identifiable {
    case episode
    case translation

    // MARK: Computed Properties

    var id: Self { self }
  }

  // MARK: SwiftUI Properties

  @State private var presentedSheet: Sheet?

  // MARK: Properties

  let video: RecentEpisodeVideo

  // MARK: Content Properties

  var body: some View {
    let card = ShowCard(
      imageURL: self.video.posterURL,
      smallImageURL: self.video.smallPosterURL,
      topChip: nil,
      bottomMetadata: [self.video.translation.author, self.video.episodeTitle],
      label: ShowTitleView(title: self.video.showTitle),
    )

    Button {
      self.present(.episode)
    } label: {
      card
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
    .showCardContextMenu(preview: card) {
      if let showID = self.video.showID {
        ShowDetailsMenuButton(showID: showID, title: self.video.showTitle)
      }

      Button {
        self.present(.episode)
      } label: {
        Text(verbatim: self.video.episodeTitle)
      }

      Button {
        self.present(.translation)
      } label: {
        Text(verbatim: self.video.translation.author)
        Text(verbatim: self.video.translation.kind.title)
      }
    }
    .adaptiveSheet(item: self.$presentedSheet) { sheet in
      switch sheet {
      case .episode:
        EpisodeDetailSheet(
          episodeID: self.video.episodeID,
          episodeLabel: self.video.episodeLabel,
          showTitle: self.video.showTitle,
        )
      case .translation:
        TranslationQualitySheet(
          translation: self.video.translation,
          episodeLabel: self.video.episodeLabel,
        )
      }
    }
  }

  // MARK: Functions

  private func present(_ sheet: Sheet) {
    withAnimation {
      self.presentedSheet = sheet
    }
  }
}
