import IchimeCore
import IchimeShowCatalog
import SwiftUI

struct StudioShowsView: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(CatalogService.self) private var catalogService
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let studioID: Int
  let studioName: String

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]

    let configuration = PaginatedShowCardConfiguration(
      title: "\(self.studioName)",
      emptyDescription: "Тайтлы студии не найдены.",
      screen: .studioShows(website: self.activeWebsite),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadStudioShows(
          studioID: self.studioID,
          baseURL: baseURL,
          offset: offset,
        )
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
      )
    }

    return PaginatedShowCardGrid(configuration: configuration)
      .id(baseURL)
  }
}
