import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import OrderedCollections
import SwiftUI

struct OngoingsSection: View {
  // MARK: Properties

  let website: Website
  let baseURL: URL
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let preferredTitleLanguage: PreferredTitleLanguage

  // MARK: Content Properties

  var body: some View {
    ShowCatalogSection(
      title: "Онгоинги",
      website: self.website,
      baseURL: self.baseURL,
      showDetailsService: self.showDetailsService,
      preferredTitleLanguage: self.preferredTitleLanguage,
    ) { offset in
      let page = try await self.service.loadOngoings(baseURL: self.baseURL, offset: offset)
      return (page.shows, page.nextOffset)
    }
  }
}
