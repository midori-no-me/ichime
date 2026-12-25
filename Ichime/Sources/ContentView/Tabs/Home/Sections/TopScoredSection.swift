import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct TopScoredSection: View {
  var body: some View {
    TopScoredFeed { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .topScored)
    }
  }
}

struct TopScoredFeed<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  @ViewBuilder let content: (PaginatedShowCardConfiguration<ShowPreview, Int, ShowPreviewCard>) -> Content

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]

    let configuration = PaginatedShowCardConfiguration(
      title: "С высоким рейтингом",
      emptyDescription: "Ничего не нашлось.",
      screen: .topScoredShows(website: self.activeWebsite),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadTopScored(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(show: show)
    }

    return self.content(configuration)
      .id(baseURL)
  }
}
