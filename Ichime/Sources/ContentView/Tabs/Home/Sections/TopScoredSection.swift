import IchimeCore
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct TopScoredSection: View {
  // MARK: Properties

  let website: Website
  let baseURL: URL
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let preferredTitleLanguage: PreferredTitleLanguage

  // MARK: Content Properties

  var body: some View {
    ShowCatalogSection(
      title: "С высоким рейтингом",
      website: self.website,
      baseURL: self.baseURL,
      showDetailsService: self.showDetailsService,
      preferredTitleLanguage: self.preferredTitleLanguage,
    ) { offset in
      let page = try await self.service.loadTopScored(baseURL: self.baseURL, offset: offset)
      return (page.shows, page.nextOffset)
    }
  }
}
