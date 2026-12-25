import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct Hentai365ContentView: View {
  // MARK: Nested Types

  enum Tabs: String {
    case home
    case search
  }

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedTabHentai365") private var selectedTab: Tabs = .home

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let anime365Preferences: WebsitePreferences
  let hentai365Preferences: WebsitePreferences
  let authSession: AuthSession
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab(value: .home) {
        Hentai365HomeView(
          selectedWebsite: self.$selectedWebsite,
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          anime365Preferences: self.anime365Preferences,
          hentai365Preferences: self.hentai365Preferences,
          authSession: self.authSession,
          showDetailsService: self.showDetailsService,
          episodeTranslationService: self.episodeTranslationService,
          catalogService: self.catalogService,
        )
      } label: {
        Label("Hentai 365", systemImage: "house")
          .tabLabelStyle()
      }

      Tab(value: .search, role: .search) {
        NavigationStack {
          Text("Поиск")
        }
      } label: {
        Label("Поиск", systemImage: "magnifyingglass")
          .tabLabelStyle(tvOS: .iconOnly)
      }
    }
    .modifier(
      WatchedConfirmationAlert(
        source: .startup,
        website: .hentai365,
        episodeTranslationService: self.episodeTranslationService,
      )
    )
  }
}
