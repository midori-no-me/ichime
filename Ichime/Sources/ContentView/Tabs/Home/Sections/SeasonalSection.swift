import IchimeCore
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct SeasonalSection: View {
  // MARK: Properties

  let period: CatalogService.Period
  let website: Website
  let baseURL: URL
  let service: CatalogService
  let showDetailsService: ShowDetailsService
  let preferredTitleLanguage: PreferredTitleLanguage

  // MARK: Computed Properties

  private var title: LocalizedStringKey {
    switch self.period {
    case .season(let season): LocalizedStringKey(season.cardLabel)
    case .year(let year): "\(String(year)) год"
    }
  }

  // MARK: Content Properties

  var body: some View {
    ShowCatalogSection(
      title: self.title,
      website: self.website,
      baseURL: self.baseURL,
      showDetailsService: self.showDetailsService,
      preferredTitleLanguage: self.preferredTitleLanguage,
      showsSeasonOnCards: self.website == .hentai365,
    ) { offset in
      let page = try await self.service.loadSeasonal(baseURL: self.baseURL, period: self.period, offset: offset)
      return (page.shows, page.nextOffset)
    }
  }
}
