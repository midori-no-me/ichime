import IchimeAuthSession
import IchimeCore
import IchimeSettings
import SwiftUI

struct ContentView: View {
  // MARK: SwiftUI Properties

  @Environment(AuthSession.self) private var authSession
  @Environment(Anime365BaseURLRepository.self) private var anime365BaseURLRepository
  @Environment(Hentai365BaseURLRepository.self) private var hentai365BaseURLRepository
  @Environment(ShikimoriBaseURLRepository.self) private var shikimoriBaseURLRepository
  @Environment(WebsitePreferences.self) private var websitePreferences
  @AppStorage("lastSelectedWebsite") private var selectedWebsite: Website = .anime365

  // MARK: Content Properties

  var body: some View {
    let websiteBaseURLs = WebsiteBaseURLs(
      anime365: self.anime365BaseURLRepository.baseURL,
      hentai365: self.hentai365BaseURLRepository.baseURL,
    )
    let baseURL = websiteBaseURLs[self.selectedWebsite]
    let preferences = self.websitePreferences[self.selectedWebsite]

    Group {
      switch self.selectedWebsite {
      case .anime365:
        Anime365ContentView(selectedWebsite: self.$selectedWebsite)
      case .hentai365:
        Hentai365ContentView(selectedWebsite: self.$selectedWebsite)
      }
    }
    .environment(preferences.pendingWatchedConfirmation)
    .environment(preferences.markAsWatched)
    .environment(\.websiteBaseURLs, websiteBaseURLs)
    .environment(\.shikimoriBaseURL, self.shikimoriBaseURLRepository.baseURL)
    .environment(\.preferredTitleLanguageOrder, preferences.titleLanguages.order)
    .environment(
      \.activeEpisodeTranslationTypes,
      [
        .anime365: Array(self.websitePreferences.anime365.episodeTranslations.activeTypes),
        .hentai365: Array(self.websitePreferences.hentai365.episodeTranslations.activeTypes),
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
