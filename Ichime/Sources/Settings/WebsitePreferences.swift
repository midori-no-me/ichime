import Foundation
import IchimeCore
import IchimeSettings

struct WebsitePreferences {
  // MARK: Properties

  let titleLanguages: PreferredTitleLanguageRepository
  let episodeTranslations: EpisodeTranslationPreferencesRepository
  let markAsWatched: MarkAsWatchedPreferenceRepository

  // MARK: Lifecycle

  @MainActor
  init(website: Website, userDefaults: UserDefaults = .standard) {
    self.titleLanguages = PreferredTitleLanguageRepository(websiteID: website.rawValue, userDefaults: userDefaults)
    self.episodeTranslations = EpisodeTranslationPreferencesRepository(
      websiteID: website.rawValue,
      userDefaults: userDefaults
    )
    self.markAsWatched = MarkAsWatchedPreferenceRepository(
      websiteID: website.rawValue,
      defaultValue: website == .anime365 ? .automatic : .never,
      userDefaults: userDefaults,
    )
  }
}
