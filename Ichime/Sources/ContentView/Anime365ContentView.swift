import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct Anime365ContentView: View {
  // MARK: Nested Types

  enum Tabs: String {
    case home
    case calendar
    case myLists
    case search
  }

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedTabAnime365") private var selectedTab: Tabs = .home

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let anime365MarkAsWatchedRepository: MarkAsWatchedPreferenceRepository
  let hentai365MarkAsWatchedRepository: MarkAsWatchedPreferenceRepository
  let anime365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
  let hentai365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab(value: .home) {
        Anime365HomeView(
          selectedWebsite: self.$selectedWebsite,
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
          anime365MarkAsWatchedRepository: self.anime365MarkAsWatchedRepository,
          hentai365MarkAsWatchedRepository: self.hentai365MarkAsWatchedRepository,
          anime365EpisodeTranslationRepository: self.anime365EpisodeTranslationRepository,
          hentai365EpisodeTranslationRepository: self.hentai365EpisodeTranslationRepository,
          authSession: self.authSession,
          currentlyWatchingService: self.currentlyWatchingService,
          showDetailsService: self.showDetailsService,
          episodeTranslationService: self.episodeTranslationService,
          catalogService: self.catalogService,
        )
      } label: {
        Label("Anime 365", systemImage: "house")
          .tabLabelStyle()
      }

      Tab(value: .calendar) {
        NavigationStack {
          Text("Календарь")
        }
      } label: {
        Label("Календарь", systemImage: "calendar")
          .tabLabelStyle()
      }

      Tab(value: .myLists) {
        NavigationStack {
          Text("Мой список")
        }
      } label: {
        Label("Мой список", systemImage: "rectangle.stack")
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
        website: .anime365,
        episodeTranslationService: self.episodeTranslationService,
      )
    )
  }
}
