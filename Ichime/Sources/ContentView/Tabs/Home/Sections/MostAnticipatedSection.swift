import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct MostAnticipatedSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let website: Website
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    PaginatedShowCardSection(
      title: "Самые ожидаемые",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .mostAnticipatedShows(website: self.website),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadMostAnticipated(
          website: self.website,
          baseURL: baseURL,
          offset: offset,
        )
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
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
