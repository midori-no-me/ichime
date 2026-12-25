import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct UpcomingSeasonSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let season: AiringSeason
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.anime365

    PaginatedShowCardSection(
      title: LocalizedStringKey(self.season.cardLabel),
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .seasonShows(website: .anime365),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadUpcomingSeason(baseURL: baseURL, season: self.season, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: .anime365,
        showDetailsService: self.showDetailsService,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.service,
        showsSeason: false,
      )
    }
    .id(self.season)
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
