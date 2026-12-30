import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct UpcomingSeasonSection: View {
  // MARK: Properties

  let season: AiringSeason

  // MARK: Content Properties

  var body: some View {
    UpcomingSeasonFeed(season: self.season) { configuration in
      PaginatedShowCardSection(configuration: configuration, route: .upcomingSeason(self.season))
    }
  }
}

struct UpcomingSeasonFeed<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let season: AiringSeason
  @ViewBuilder let content: (PaginatedShowCardConfiguration<ShowPreview, Int, ShowPreviewCard>) -> Content

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.anime365

    let configuration = PaginatedShowCardConfiguration(
      title: LocalizedStringKey(self.season.cardLabel),
      emptyDescription: "Ничего не нашлось.",
      screen: .seasonShows(website: .anime365),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadUpcomingSeason(
          baseURL: baseURL,
          season: self.season,
          offset: offset,
        )
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        showsSeason: false,
      )
    }

    return self.content(configuration)
      .id(self.season)
      .id(self.shikimoriBaseURL)
      .id(baseURL)
  }
}
