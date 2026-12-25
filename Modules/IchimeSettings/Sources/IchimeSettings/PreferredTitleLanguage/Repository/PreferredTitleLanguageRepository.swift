import Foundation
import ObservableDefaults
import OrderedCollections

@ObservableDefaults @MainActor public final class PreferredTitleLanguageRepository {
  // MARK: Static Properties

  nonisolated public static let defaultOrder = OrderedSet(PreferredTitleLanguage.allCases)

  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "preferredTitleLanguageOrder")
  private var languageIDs: [String]? = nil

  // MARK: Computed Properties

  public var order: OrderedSet<PreferredTitleLanguage> {
    get {
      guard let languageIDs = self.languageIDs else { return Self.defaultOrder }

      let languages = OrderedSet(languageIDs.compactMap(PreferredTitleLanguage.init(rawValue:)))
      return languages.union(Self.defaultOrder)
    }
    set { self.languageIDs = newValue.map(\.rawValue) }
  }

  // MARK: Lifecycle

  public convenience init(websiteID: String, userDefaults: UserDefaults = .standard) {
    self.init(userDefaults: userDefaults, prefix: "\(websiteID)_")
  }
}
