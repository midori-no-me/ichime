import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class PreferredTitleLanguageRepository {
  @DefaultsKey(userDefaultsKey: "preferredTitleLanguage")
  private var value: PreferredTitleLanguage = .romaji

  public func get() -> PreferredTitleLanguage { self.value }

  public func update(_ value: PreferredTitleLanguage) { self.value = value }
}
