import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class MarkAsWatchedPreferenceRepository {
  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "markAsWatchedPreference")
  private var value: MarkAsWatchedPreference? = nil

  @Ignore private var defaultValue: MarkAsWatchedPreference = .never

  // MARK: Lifecycle

  public convenience init(
    websiteID: String,
    defaultValue: MarkAsWatchedPreference,
    userDefaults: UserDefaults = .standard,
  ) {
    self.init(userDefaults: userDefaults, prefix: "\(websiteID)_")
    self.defaultValue = defaultValue
  }

  // MARK: Functions

  public func get() -> MarkAsWatchedPreference { self.value ?? self.defaultValue }

  public func update(_ value: MarkAsWatchedPreference) { self.value = value }
}
