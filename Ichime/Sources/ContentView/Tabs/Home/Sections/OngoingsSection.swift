import IchimeCore
import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct OngoingsSection: View {
  var body: some View {
    OngoingsFeed { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .ongoings)
    }
  }
}

struct OngoingsFeed<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  @ViewBuilder let content: (PaginatedShowCardConfiguration<ShowPreview, Int, ShowPreviewCard>) -> Content

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]
    let currentSeason = AiringSeason.current()

    let configuration = PaginatedShowCardConfiguration(
      title: "Онгоинги",
      emptyDescription: "Ничего не нашлось.",
      screen: .ongoingShows(website: self.activeWebsite),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadOngoings(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        showsSeason: show.airingSeason != currentSeason,
      )
    }

    return self.content(configuration)
      .id(baseURL)
  }
}
