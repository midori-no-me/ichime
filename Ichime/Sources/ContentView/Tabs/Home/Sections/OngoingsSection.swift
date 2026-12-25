import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct OngoingsSection: View {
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
    let currentSeason = AiringSeason.current()

    PaginatedShowCardSection(
      title: "Онгоинги",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .ongoingShows(website: self.website),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadOngoings(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
        showDetailsService: self.showDetailsService,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.service,
        showsSeason: show.airingSeason != currentSeason,
      )
    }
    .id(baseURL)
  }
}
