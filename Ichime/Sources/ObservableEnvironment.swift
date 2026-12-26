import IchimeAuthSession
import IchimeSettings
import Observation
import SwiftUI

struct ObservableEnvironmentKey<Value: AnyObject & Observable> {}

extension Environment {
  init(_: ObservableEnvironmentKey<Value>) where Value: AnyObject, Value: Observable {
    self.init(Value.self)
  }
}

extension ObservableEnvironmentKey where Value == AuthSession {
  static var authSession: Self { Self() }
}

extension ObservableEnvironmentKey where Value == Anime365BaseURLRepository {
  static var anime365BaseURLRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == Hentai365BaseURLRepository {
  static var hentai365BaseURLRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == ShikimoriBaseURLRepository {
  static var shikimoriBaseURLRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == WebsitePreferences {
  static var websitePreferences: Self { Self() }
}

extension ObservableEnvironmentKey where Value == PlaybackPlayerRepository {
  static var playbackPlayerRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == ImageQualityPreferenceRepository {
  static var imageQualityPreferenceRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == MarkAsWatchedPreferenceRepository {
  static var markAsWatchedPreferenceRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == PendingWatchedConfirmationRepository {
  static var pendingWatchedConfirmationRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == EpisodeTranslationPreferencesRepository {
  static var episodeTranslationPreferencesRepository: Self { Self() }
}

extension ObservableEnvironmentKey where Value == PreferredTitleLanguageRepository {
  static var preferredTitleLanguageRepository: Self { Self() }
}
