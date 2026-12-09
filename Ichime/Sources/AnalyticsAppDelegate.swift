import AppMetricaCore
import UIKit

final class AnalyticsAppDelegate: NSObject, UIApplicationDelegate {
  // MARK: Nested Types

  struct Profile: Equatable {
    let userID: Int
    let hasPremium: Bool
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
