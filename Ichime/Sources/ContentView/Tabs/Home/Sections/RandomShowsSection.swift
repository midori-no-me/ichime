import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct RandomShowsSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.hentai365

    PaginatedShowCardSection(
      title: "Случайные",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .randomShows(website: .hentai365),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadRandom(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: .hentai365,
        showDetailsService: self.showDetailsService,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.service,
      )
    }
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
