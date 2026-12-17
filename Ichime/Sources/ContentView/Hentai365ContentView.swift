import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct Hentai365ContentView: View {
  enum Tabs: String {
    case home
    case search
  }

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let showDetailsService: ShowDetailsService
  let catalogService: CatalogService

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedTabHentai365") private var selectedTab: Tabs = .home

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab(Website.hentai365.title, systemImage: "house", value: .home) {
        Hentai365HomeView(
          selectedWebsite: self.$selectedWebsite,
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
          authSession: self.authSession,
          showDetailsService: self.showDetailsService,
          catalogService: self.catalogService,
        )
      }

      Tab("Поиск", systemImage: "magnifyingglass", value: .search, role: .search) {
        NavigationStack {
          Text("Поиск")
        }
      }
    }
  }
}
