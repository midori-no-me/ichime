import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct MostAnticipatedSection: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  var showsGrid = false

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]

    PaginatedShowCardSection(
      title: "Самые ожидаемые",
      emptyDescription: "Ничего не нашлось.",
      route: .mostAnticipated,
      gridScreen: .mostAnticipatedShows(website: self.activeWebsite),
      showsGrid: self.showsGrid,
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadMostAnticipated(
          website: self.activeWebsite,
          baseURL: baseURL,
          offset: offset,
        )
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(show: show)
    }
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
