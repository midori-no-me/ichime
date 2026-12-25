import IchimeAnalytics
import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct SeasonalSection: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  var showsGrid = false
  let period: CatalogService.Period

  // MARK: Computed Properties

  private var title: LocalizedStringKey {
    switch self.period {
    case .season(let season): LocalizedStringKey(season.cardLabel)
    case .year(let year): "\(String(year)) год"
    }
  }

  private var gridScreen: Screen {
    switch self.period {
    case .season: .seasonShows(website: self.activeWebsite)
    case .year: .showsByYear(website: self.activeWebsite)
    }
  }

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]

    PaginatedShowCardSection(
      title: self.title,
      emptyDescription: "Ничего не нашлось.",
      route: .seasonal(self.period),
      gridScreen: self.gridScreen,
      showsGrid: self.showsGrid,
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadSeasonal(baseURL: baseURL, period: self.period, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        showsSeason: self.activeWebsite == .hentai365,
      )
    }
    .id(self.period)
    .id(baseURL)
  }
}
