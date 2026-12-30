import IchimeAuthSession
import IchimeCore
import IchimeSettings
import SwiftUI

struct ContentView: View {
  // MARK: SwiftUI Properties

  @Environment(.authSession) private var authSession
  @Environment(.anime365BaseURLRepository) private var anime365BaseURLRepository
  @Environment(.hentai365BaseURLRepository) private var hentai365BaseURLRepository
  @Environment(.shikimoriBaseURLRepository) private var shikimoriBaseURLRepository
  @Environment(.websitePreferences) private var websitePreferences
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
        Anime365ContentView()
      case .hentai365:
        Hentai365ContentView()
      }
    }
    .environment(\.activeWebsite, self.selectedWebsite)
    .environment(\.websiteSelection, self.$selectedWebsite)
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
      ],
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
  @Entry var activeWebsite: Website = .anime365
  @Entry var websiteSelection: Binding<Website> = .constant(.anime365)

  @Entry var websiteBaseURLs = WebsiteBaseURLs(
    anime365: Anime365BaseURLRepository.defaultValue,
    hentai365: Hentai365BaseURLRepository.defaultValue,
  )
  @Entry var shikimoriBaseURL: URL = ShikimoriBaseURLRepository.defaultValue
  @Entry var preferredTitleLanguageOrder = PreferredTitleLanguageRepository.defaultOrder
  @Entry var activeEpisodeTranslationTypes: [Website: [EpisodeTranslationType]] = [:]
}

extension KeyPath where Root == EnvironmentValues, Value == Website {
  static var activeWebsite: KeyPath<EnvironmentValues, Website> { \.activeWebsite }
}

extension KeyPath where Root == EnvironmentValues, Value == Binding<Website> {
  static var websiteSelection: KeyPath<EnvironmentValues, Value> { \.websiteSelection }
}
