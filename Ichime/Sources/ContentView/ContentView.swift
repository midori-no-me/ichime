import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct ContentView: View {
  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedWebsite") private var selectedWebsite: Website = .anime365

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService
  let showDetailsService: ShowDetailsService
  let catalogService: CatalogService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.selectedWebsite.baseURL(
      anime365: self.anime365BaseURLRepository,
      hentai365: self.hentai365BaseURLRepository,
    )

    Group {
      switch self.selectedWebsite {
      case .anime365:
        Anime365ContentView(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
          authSession: self.authSession,
          currentlyWatchingService: self.currentlyWatchingService,
          showDetailsService: self.showDetailsService,
          catalogService: self.catalogService,
          selectedWebsite: self.$selectedWebsite,
        )
      case .hentai365:
        Hentai365ContentView(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
          authSession: self.authSession,
          showDetailsService: self.showDetailsService,
          catalogService: self.catalogService,
          selectedWebsite: self.$selectedWebsite,
        )
      }
    }
    .task(id: baseURL) {
      try? await self.authSession.refresh(baseURL: baseURL)
    }
  }
}
