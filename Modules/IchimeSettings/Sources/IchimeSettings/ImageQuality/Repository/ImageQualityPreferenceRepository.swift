import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class ImageQualityPreferenceRepository {
  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "coverQuality")
  private var value: ImageQualityPreference = .automatic

  // MARK: Functions

  public func get() -> ImageQualityPreference { self.value }

  public func update(_ value: ImageQualityPreference) { self.value = value }
}
