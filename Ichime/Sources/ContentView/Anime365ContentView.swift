import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct Anime365ContentView: View {
  enum Tabs: String {
    case home
    case calendar
    case myLists
    case search
  }

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService
  let ongoingsService: OngoingsService
  let showDetailsService: ShowDetailsService
  let showSeasonalService: ShowSeasonalService
  let topScoredService: TopScoredService

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedTabAnime365") private var selectedTab: Tabs = .home

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab("Главная", systemImage: "house", value: .home) {
        Anime365HomeView(
          selectedWebsite: self.$selectedWebsite,
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
          authSession: self.authSession,
          currentlyWatchingService: self.currentlyWatchingService,
          ongoingsService: self.ongoingsService,
          showDetailsService: self.showDetailsService,
          showSeasonalService: self.showSeasonalService,
          topScoredService: self.topScoredService,
        )
      }

      Tab("Календарь", systemImage: "calendar", value: .calendar) {
        NavigationStack {
          Text("Календарь")
        }
      }

      Tab("Мой список", systemImage: "rectangle.stack", value: .myLists) {
        NavigationStack {
          Text("Мой список")
        }
      }

      Tab("Поиск", systemImage: "magnifyingglass", value: .search, role: .search) {
        NavigationStack {
          Text("Поиск")
        }
      }
    }
  }
}
