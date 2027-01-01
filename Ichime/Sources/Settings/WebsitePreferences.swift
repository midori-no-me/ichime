import Foundation
import IchimeCore
import IchimeSettings
import Observation

@MainActor
@Observable
final class WebsitePreferences {
  // MARK: Nested Types

  struct Site {
    // MARK: Properties

    let titleLanguages: PreferredTitleLanguageRepository
    let episodeTranslations: EpisodeTranslationPreferencesRepository
    let markAsWatched: MarkAsWatchedPreferenceRepository
    let pendingWatchedConfirmation: PendingWatchedConfirmationRepository
    let recentSearches: RecentSearchesRepository

    // MARK: Lifecycle

    @MainActor
    init(website: Website, userDefaults: UserDefaults) {
      self.titleLanguages = PreferredTitleLanguageRepository(websiteID: website.rawValue, userDefaults: userDefaults)
      self.episodeTranslations = EpisodeTranslationPreferencesRepository(
        websiteID: website.rawValue,
        userDefaults: userDefaults,
      )
      self.markAsWatched = MarkAsWatchedPreferenceRepository(
        websiteID: website.rawValue,
        defaultValue: website == .anime365 ? .automatic : .never,
        userDefaults: userDefaults,
      )
      self.pendingWatchedConfirmation = PendingWatchedConfirmationRepository(
        websiteID: website.rawValue,
        userDefaults: userDefaults,
      )
      self.recentSearches = RecentSearchesRepository(websiteID: website.rawValue, userDefaults: userDefaults)
    }
  }

  // MARK: Properties

  let anime365: Site
  let hentai365: Site

  // MARK: Lifecycle

  init(userDefaults: UserDefaults = .standard) {
    self.anime365 = Site(website: .anime365, userDefaults: userDefaults)
    self.hentai365 = Site(website: .hentai365, userDefaults: userDefaults)
  }

  // MARK: Functions

  subscript(website: Website) -> Site {
    switch website {
    case .anime365: self.anime365
    case .hentai365: self.hentai365
    }
  }
}
