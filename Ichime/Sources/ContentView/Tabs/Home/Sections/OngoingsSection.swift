import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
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
    let currentSeason = AiringSeason.current()

    PaginatedShowCardSection(
      title: "Онгоинги",
      emptyDescription: "Ничего не нашлось.",
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.service.loadOngoings(baseURL: baseURL, offset: offset)
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
        showDetailsService: self.showDetailsService,
        showsSeason: show.airingSeason != currentSeason,
      )
    } headerDestination: {
      Text("Тут будет сетка из карточек")
    }
    .id(baseURL)
  }
}
