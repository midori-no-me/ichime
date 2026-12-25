import IchimeCore
import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct OngoingsSection: View {
  // MARK: SwiftUI Properties

  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let website: Website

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
        let page = try await self.catalogService.loadOngoings(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
        showsSeason: show.airingSeason != currentSeason,
      )
    }
    .id(baseURL)
  }
}
