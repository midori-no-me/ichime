import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct RandomShowsSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let service: CatalogService
  let showDetailsService: ShowDetailsService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.hentai365

    PaginatedShowCardSection(
      title: "Случайные",
      emptyDescription: "Ничего не нашлось.",
      initialCursor: 0,
      loadPage: { _ in
        let page = try await self.service.loadRandom(baseURL: baseURL)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: .hentai365,
        showDetailsService: self.showDetailsService,
      )
    } headerDestination: {
      Text("Тут будет сетка из карточек")
    }
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
