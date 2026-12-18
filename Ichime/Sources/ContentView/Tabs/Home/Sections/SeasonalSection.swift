import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct SeasonalSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let period: CatalogService.Period
  let website: Website
  let service: CatalogService
  let showDetailsService: ShowDetailsService

  // MARK: Computed Properties

  private var title: LocalizedStringKey {
    switch self.period {
    case .season(let season): LocalizedStringKey(season.cardLabel)
    case .year(let year): "\(String(year)) год"
    }
  }

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    ShowCatalogSection(
      title: self.title,
      website: self.website,
      showDetailsService: self.showDetailsService,
      showsSeasonOnCards: self.website == .hentai365,
    ) { offset in
      let page = try await self.service.loadSeasonal(baseURL: baseURL, period: self.period, offset: offset)
      return (page.shows, page.nextOffset)
    }
    .id(self.period)
    .id(baseURL)
  }
}
