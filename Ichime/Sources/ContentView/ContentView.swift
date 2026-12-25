import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct ContentView: View {
  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedWebsite") private var selectedWebsite: Website = .anime365

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let anime365Preferences: WebsitePreferences
  let hentai365Preferences: WebsitePreferences
  let anime365PendingWatchedConfirmationRepository: PendingWatchedConfirmationRepository
  let hentai365PendingWatchedConfirmationRepository: PendingWatchedConfirmationRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService

  // MARK: Content Properties

  var body: some View {
    let websiteBaseURLs = WebsiteBaseURLs(
      anime365: self.anime365BaseURLRepository.baseURL,
      hentai365: self.hentai365BaseURLRepository.baseURL,
    )
    let baseURL = websiteBaseURLs[self.selectedWebsite]
    let preferences = self.selectedWebsite == .anime365 ? self.anime365Preferences : self.hentai365Preferences

    Group {
      switch self.selectedWebsite {
      case .anime365:
        Anime365ContentView(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          anime365Preferences: self.anime365Preferences,
          hentai365Preferences: self.hentai365Preferences,
          authSession: self.authSession,
          currentlyWatchingService: self.currentlyWatchingService,
          showDetailsService: self.showDetailsService,
          episodeTranslationService: self.episodeTranslationService,
          catalogService: self.catalogService,
          selectedWebsite: self.$selectedWebsite,
        )
        .environment(self.anime365PendingWatchedConfirmationRepository)
        .environment(self.anime365Preferences.markAsWatched)
      case .hentai365:
        Hentai365ContentView(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          anime365Preferences: self.anime365Preferences,
          hentai365Preferences: self.hentai365Preferences,
          authSession: self.authSession,
          showDetailsService: self.showDetailsService,
          episodeTranslationService: self.episodeTranslationService,
          catalogService: self.catalogService,
          selectedWebsite: self.$selectedWebsite,
        )
        .environment(self.hentai365PendingWatchedConfirmationRepository)
        .environment(self.hentai365Preferences.markAsWatched)
      }
    }
    .environment(self.authSession)
    .environment(self.anime365BaseURLRepository)
    .environment(self.hentai365BaseURLRepository)
    .environment(\.websiteBaseURLs, websiteBaseURLs)
    .environment(\.shikimoriBaseURL, self.shikimoriBaseURLRepository.baseURL)
    .environment(\.preferredTitleLanguageOrder, preferences.titleLanguages.order)
    .environment(
      \.activeEpisodeTranslationTypes,
      [
        .anime365: Array(self.anime365Preferences.episodeTranslations.activeTypes),
        .hentai365: Array(self.hentai365Preferences.episodeTranslations.activeTypes),
      ]
    )
    .task(id: baseURL) {
      try? await self.authSession.refresh(baseURL: baseURL)
    }
  }
}

struct WebsiteBaseURLs {
  // MARK: Properties

  let anime365: URL
  let hentai365: URL

  // MARK: Functions

  subscript(website: Website) -> URL {
    switch website {
    case .anime365: self.anime365
    case .hentai365: self.hentai365
    }
  }
}

extension EnvironmentValues {
  @Entry var websiteBaseURLs = WebsiteBaseURLs(
    anime365: Anime365BaseURLRepository.defaultValue,
    hentai365: Hentai365BaseURLRepository.defaultValue,
  )
  @Entry var shikimoriBaseURL: URL = ShikimoriBaseURLRepository.defaultValue
  @Entry var preferredTitleLanguageOrder = PreferredTitleLanguageRepository.defaultOrder
  @Entry var activeEpisodeTranslationTypes: [Website: [EpisodeTranslationType]] = [:]
}
