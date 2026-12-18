import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class PreferredTitleLanguageRepository {
  // MARK: Static Properties

  nonisolated public static let defaultValue: PreferredTitleLanguage = .romaji

  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "preferredTitleLanguage")
  private var value: PreferredTitleLanguage = PreferredTitleLanguageRepository.defaultValue

  // MARK: Functions

  public func get() -> PreferredTitleLanguage { self.value }

  public func update(_ value: PreferredTitleLanguage) { self.value = value }
}
