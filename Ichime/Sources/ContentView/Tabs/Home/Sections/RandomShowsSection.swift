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

    ShowCatalogSection(
      title: "Случайные",
      website: .hentai365,
      showDetailsService: self.showDetailsService,
    ) { _ in
      let page = try await self.service.loadRandom(baseURL: baseURL)
      return (page.shows, page.nextOffset)
    }
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
