import AppMetricaCore
import SwiftUI

public struct AnalyticsProfile: Equatable {
  // MARK: Properties

  let userID: Int
  let hasPremium: Bool

  // MARK: Lifecycle

  public init(userID: Int, hasPremium: Bool) {
    self.userID = userID
    self.hasPremium = hasPremium
  }
}

extension EnvironmentValues {
  @Entry public var reportAnalyticsEvent: @MainActor (AnalyticsEvent) -> Void = { _ in }
}

extension KeyPath where Root == EnvironmentValues, Value == @MainActor (AnalyticsEvent) -> Void {
  public static var reportAnalyticsEvent: KeyPath<EnvironmentValues, Value> { \.reportAnalyticsEvent }
}

extension View {
  public func analytics(profile: AnalyticsProfile?) -> some View {
    self.environment(\.reportAnalyticsEvent, Analytics.report)
      .onChange(of: profile, initial: true) { _, profile in
        Analytics.updateProfile(profile)
      }
  }
}

@MainActor
private enum Analytics {
  static func report(_ event: AnalyticsEvent) {
    let name: String
    let parameters: [String: Any]
    switch event {
    case .screenView(let screen):
      name = "screen_view"
      parameters = screen.analyticsParameters
    case .translationPlay(let player, let website, let translationLanguage, let translationKind, let videoHeight):
      name = "translation_play"
      parameters = [
        "player": player.rawValue,
        "website": website.rawValue,
        "translation_language": translationLanguage ?? "unknown",
        "translation_kind": translationKind ?? "unknown",
        "video_height": videoHeight,
      ]
    }

    AppMetrica.reportEvent(name: name, parameters: parameters, onFailure: nil)
  }

  static func updateProfile(_ profile: AnalyticsProfile?) {
    AppMetrica.userProfileID = profile.map { "anime365:\($0.userID)" }
    guard let profile else { return }

    let premiumStatus = ProfileAttribute.customBool("hasPremium").withValue(profile.hasPremium)
    AppMetrica.reportUserProfile(UserProfile(updates: [premiumStatus]), onFailure: nil)
  }
}
