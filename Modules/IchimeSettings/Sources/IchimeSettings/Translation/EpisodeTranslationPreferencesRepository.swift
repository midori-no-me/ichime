import Foundation
import ObservableDefaults
import OrderedCollections

@ObservableDefaults @MainActor public final class EpisodeTranslationPreferencesRepository {
  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "activeEpisodeTranslationTypes")
  private var activeTypeIDs: [String]? = nil

  // MARK: Computed Properties

  public var activeTypes: OrderedSet<EpisodeTranslationType> {
    get {
      guard let activeTypeIDs = self.activeTypeIDs else {
        return OrderedSet(EpisodeTranslationType.allCases)
      }

      return OrderedSet(activeTypeIDs.compactMap(EpisodeTranslationType.init(rawValue:)))
    }
    set { self.activeTypeIDs = newValue.map(\.rawValue) }
  }

  // MARK: Lifecycle

  public convenience init(websiteID: String, userDefaults: UserDefaults = .standard) {
    self.init(userDefaults: userDefaults, prefix: "\(websiteID)_")

    if self.activeTypeIDs == nil, let legacyTypeIDs = userDefaults.stringArray(forKey: "activeTranslationTypes") {
      self.activeTypeIDs = legacyTypeIDs
    }
  }
}
