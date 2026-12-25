import IchimeShowCatalog
import SwiftUI

struct RandomShowsSection: View {
  var body: some View {
    RandomShowsFeed { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .random)
    }
  }
}

struct RandomShowsFeed<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL
  @Environment(CatalogService.self) private var catalogService

  // MARK: Properties

  @ViewBuilder let content: (PaginatedShowCardConfiguration<ShowPreview, Int, ShowPreviewCard>) -> Content

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.hentai365

    let configuration = PaginatedShowCardConfiguration(
      title: "Случайные",
      emptyDescription: "Ничего не нашлось.",
      screen: .randomShows(website: .hentai365),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadRandom(baseURL: baseURL, offset: offset)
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
