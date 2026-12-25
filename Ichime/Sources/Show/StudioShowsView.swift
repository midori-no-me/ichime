import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct StudioShowsView: View {
  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let studio: ShowDetails.Studio
  let website: Website
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    PaginatedShowCardGrid(
      title: "\(self.studio.name)",
      emptyDescription: "Тайтлы студии не найдены.",
      screen: .studioShows(website: self.website),
      initialCursor: 0,
      loadPage: { offset in
        let page = try await self.catalogService.loadStudioShows(
          studioID: self.studio.id,
          baseURL: baseURL,
          offset: offset,
        )
        return (page.shows, page.nextOffset)
      },
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
        showDetailsService: self.showDetailsService,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.catalogService,
      )
    }
    .id(baseURL)
  }
}
