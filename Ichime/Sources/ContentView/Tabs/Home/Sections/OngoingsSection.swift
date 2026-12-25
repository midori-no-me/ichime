import IchimeCore
import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct OngoingsSection: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]
    let currentSeason = AiringSeason.current()

    PaginatedShowCardSection(
      title: "Онгоинги",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .ongoingShows(website: self.activeWebsite),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadOngoings(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        showsSeason: show.airingSeason != currentSeason,
      )
    }
    .id(baseURL)
  }
}
