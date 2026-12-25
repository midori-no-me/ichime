import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct TopScoredSection: View {
  // MARK: SwiftUI Properties

  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let website: Website

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    PaginatedShowCardSection(
      title: "С высоким рейтингом",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .topScoredShows(website: self.website),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadTopScored(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
      )
    }
    .id(baseURL)
  }
}
