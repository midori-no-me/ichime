import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct TopScoredSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let website: Website
  let service: CatalogService
  let showDetailsService: ShowDetailsService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    ShowCatalogSection(
      title: "С высоким рейтингом",
      website: self.website,
      showDetailsService: self.showDetailsService,
    ) { offset in
      let page = try await self.service.loadTopScored(baseURL: baseURL, offset: offset)
      return (page.shows, page.nextOffset)
    }
    .id(baseURL)
  }
}
