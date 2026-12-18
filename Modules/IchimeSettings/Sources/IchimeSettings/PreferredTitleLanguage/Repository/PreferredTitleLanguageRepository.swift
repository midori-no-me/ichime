import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class PreferredTitleLanguageRepository {
  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "preferredTitleLanguage")
  private var value: PreferredTitleLanguage = .romaji

  // MARK: Functions

  public func get() -> PreferredTitleLanguage { self.value }

  public func update(_ value: PreferredTitleLanguage) { self.value = value }
}
