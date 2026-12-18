import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct MostAnticipatedSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let website: Website
  let service: CatalogService
  let showDetailsService: ShowDetailsService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    ShowCatalogSection(
      title: "Самые ожидаемые",
      website: self.website,
      showDetailsService: self.showDetailsService,
    ) { offset in
      let page = try await self.service.loadMostAnticipated(
        website: self.website,
        baseURL: baseURL,
        offset: offset,
      )
      return (page.shows, page.nextOffset)
    }
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
