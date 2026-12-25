import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct TopScoredSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let website: Website
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    PaginatedShowCardSection(
      title: "С высоким рейтингом",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .topScoredShows(website: self.website),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadTopScored(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
        showDetailsService: self.showDetailsService,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.service,
      )
    }
    .id(baseURL)
  }
}
