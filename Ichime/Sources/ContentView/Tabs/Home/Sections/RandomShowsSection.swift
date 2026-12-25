import IchimeShowCatalog
import SwiftUI

struct RandomShowsSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL
  @Environment(CatalogService.self) private var catalogService

  // MARK: Properties

  var showsGrid = false

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.hentai365

    PaginatedShowCardSection(
      title: "Случайные",
      emptyDescription: "Ничего не нашлось.",
      route: .random,
      gridScreen: .randomShows(website: .hentai365),
      showsGrid: self.showsGrid,
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadRandom(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(show: show)
    }
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
