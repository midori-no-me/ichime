import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor final class PreferredTitleLanguageRepository {
  @DefaultsKey(userDefaultsKey: "preferredTitleLanguage")
  private var value: PreferredTitleLanguage = .romaji

  func get() -> PreferredTitleLanguage { self.value }

  func update(_ value: PreferredTitleLanguage) { self.value = value }
}
