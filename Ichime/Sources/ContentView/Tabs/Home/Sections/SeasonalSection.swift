import IchimeAnalytics
import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct SeasonalSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let period: CatalogService.Period
  let website: Website
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Computed Properties

  private var title: LocalizedStringKey {
    switch self.period {
    case .season(let season): LocalizedStringKey(season.cardLabel)
    case .year(let year): "\(String(year)) год"
    }
  }

  private var gridScreen: Screen {
    switch self.period {
    case .season: .seasonShows(website: self.website)
    case .year: .showsByYear(website: self.website)
    }
  }

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    PaginatedShowCardSection(
      title: self.title,
      emptyDescription: "Ничего не нашлось.",
      gridScreen: self.gridScreen,
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadSeasonal(baseURL: baseURL, period: self.period, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
        showDetailsService: self.showDetailsService,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.service,
        showsSeason: self.website == .hentai365,
      )
    }
    .id(self.period)
    .id(baseURL)
  }
}
