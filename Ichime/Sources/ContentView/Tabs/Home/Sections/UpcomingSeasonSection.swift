import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct UpcomingSeasonSection: View {
  // MARK: SwiftUI Properties

  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  var showsGrid = false
  let season: AiringSeason

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.anime365

    PaginatedShowCardSection(
      title: LocalizedStringKey(self.season.cardLabel),
      emptyDescription: "Ничего не нашлось.",
      route: .upcomingSeason(self.season),
      gridScreen: .seasonShows(website: .anime365),
      showsGrid: self.showsGrid,
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadUpcomingSeason(
          baseURL: baseURL,
          season: self.season,
          offset: offset
        )
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        showsSeason: false,
      )
    }
    .id(self.season)
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
