import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct MostAnticipatedSection: View {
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
      title: "Самые ожидаемые",
      emptyDescription: "Ничего не нашлось.",
      gridScreen: .mostAnticipatedShows(website: self.website),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadMostAnticipated(
          website: self.website,
          baseURL: baseURL,
          offset: offset,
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
