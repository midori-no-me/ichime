import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct UpcomingSeasonSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let season: AiringSeason
  let service: CatalogService
  let showDetailsService: ShowDetailsService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs.anime365

    ShowCatalogSection(
      title: LocalizedStringKey(self.season.cardLabel),
      website: .anime365,
      showDetailsService: self.showDetailsService,
      showsSeasonOnCards: false,
    ) { offset in
      let page = try await self.service.loadUpcomingSeason(baseURL: baseURL, season: self.season, offset: offset)
      return (page.shows, page.nextOffset)
    }
    .id(self.season)
    .id(self.shikimoriBaseURL)
    .id(baseURL)
  }
}
