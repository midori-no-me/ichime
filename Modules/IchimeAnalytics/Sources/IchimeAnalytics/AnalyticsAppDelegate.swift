import AppMetricaCore
import UIKit

public final class AnalyticsAppDelegate: NSObject, UIApplicationDelegate {
  public func application(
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
}
