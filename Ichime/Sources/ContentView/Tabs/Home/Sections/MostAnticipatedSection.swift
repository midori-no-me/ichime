import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct MostAnticipatedSection: View {
  var body: some View {
    MostAnticipatedFeed { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .mostAnticipated)
    }
  }
}

struct MostAnticipatedFeed<Content: View>: View {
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
      title: "Самые ожидаемые",
      emptyDescription: "Ничего не нашлось.",
      screen: .mostAnticipatedShows(website: self.activeWebsite),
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

    return self.content(configuration)
      .id(self.shikimoriBaseURL)
      .id(baseURL)
  }
}
