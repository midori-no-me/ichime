import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct TopScoredSection: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]

    PaginatedShowCardSection(
      title: "С высоким рейтингом",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .topScoredShows(website: self.activeWebsite),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadTopScored(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(show: show)
    }
    .id(baseURL)
  }
}
