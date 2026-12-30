import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct MostPopularSection: View {
  var body: some View {
    MostPopularFeed { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .mostPopular)
    }
  }
}

struct MostPopularFeed<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  @ViewBuilder let content: (PaginatedShowCardConfiguration<ShowPreview, Int, ShowPreviewCard>) -> Content

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]

    let configuration = PaginatedShowCardConfiguration(
      title: "Наиболее популярные",
      emptyDescription: "Ничего не нашлось.",
      screen: .mostPopularShows(website: self.activeWebsite),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadMostPopular(
          website: self.activeWebsite,
          baseURL: baseURL,
          offset: offset,
        )
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(show: show)
    }

    return self.content(configuration)
      .id(self.shikimoriBaseURL)
      .id(baseURL)
  }
}
