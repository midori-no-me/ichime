import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import OrderedCollections
import SwiftUI

struct OngoingsSection: View {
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
      title: "Онгоинги",
      website: self.website,
      showDetailsService: self.showDetailsService,
    ) { offset in
      let page = try await self.service.loadOngoings(baseURL: baseURL, offset: offset)
      return (page.shows, page.nextOffset)
    }
    .id(baseURL)
  }
}
