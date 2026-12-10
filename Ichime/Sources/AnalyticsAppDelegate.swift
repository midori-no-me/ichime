import AppMetricaCore
import IchimeCore
import UIKit

final class AnalyticsAppDelegate: NSObject, UIApplicationDelegate {
  // MARK: Nested Types

  struct Profile: Equatable {
    let userID: Int
    let hasPremium: Bool
  }

  enum Screen: String {
    case show
    case home
  }

  // MARK: Static Functions

  static func reportScreenView(_ screen: Screen, website: Website) {
    AppMetrica.reportEvent(
      name: "screen_view",
      parameters: [
        "screen": screen.rawValue,
        "website": website.rawValue,
      ],
      onFailure: nil,
    )
  }

  static func reportScreenView(_ screen: Screen, website: Website, showID: Int) {
    AppMetrica.reportEvent(
      name: "screen_view",
      parameters: [
        "screen": screen.rawValue,
        "website": website.rawValue,
        "show_id": showID,
      ],
      onFailure: nil,
    )
  }

  // MARK: Functions

  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?,
  ) -> Bool {
    guard
      let key = Bundle.main.object(forInfoDictionaryKey: "AppMetricaAPIKey") as? String,
      UUID(uuidString: key) != nil,
      let configuration = AppMetricaConfiguration(apiKey: key)
    else {
      return true
    }

    configuration.locationTracking = false
    configuration.advertisingIdentifierTrackingEnabled = false
    configuration.revenueAutoTrackingEnabled = false
    configuration.appOpenTrackingEnabled = false
    AppMetrica.activate(with: configuration)
    return true
  }

  func updateAnalyticsProfile(_ profile: Profile?) {
    AppMetrica.userProfileID = profile.map { "anime365:\($0.userID)" }
    guard let profile else { return }

    let premiumStatus = ProfileAttribute.customBool("hasPremium").withValue(profile.hasPremium)
    AppMetrica.reportUserProfile(UserProfile(updates: [premiumStatus]), onFailure: nil)
  }
}
