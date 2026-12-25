import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct MostPopularSection: View {
  // MARK: SwiftUI Properties

  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let website: Website

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    PaginatedShowCardSection(
      title: "Наиболее популярные",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .mostPopularShows(website: self.website),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadMostPopular(
          website: self.website,
          baseURL: baseURL,
          offset: offset
        )
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
      )
    }
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
