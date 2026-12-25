import AppMetricaCore
import IchimeCore
import IchimeSettings
import UIKit

final class AnalyticsAppDelegate: NSObject, UIApplicationDelegate {
  // MARK: Nested Types

  struct Profile: Equatable {
    let userID: Int
    let hasPremium: Bool
  }

  enum Screen {
    case settings
    case settingsWebsite(website: Website)
    case settingsWebsiteDomain(website: Website)
    case settingsEpisodeTranslations(website: Website)
    case settingsTitleLanguageOrder(website: Website)
    case settingsShikimoriDomain
    case home(website: Website)
    case show(website: Website)
    case profile
    case signIn
    case episodeList(website: Website)
    case episodeTranslations(website: Website)
    case translationQuality(website: Website)
    case ongoingShows(website: Website)
    case currentlyWatchingShows(website: Website)
    case seasonShows(website: Website)
    case topScoredShows(website: Website)
    case mostPopularShows(website: Website)
    case mostAnticipatedShows(website: Website)
    case randomShows(website: Website)
    case showsByYear(website: Website)
    case studioShows(website: Website)

    // MARK: Computed Properties

    var analyticsParameters: [String: String] {
      let (name, website): (String, Website?) =
        switch self {
        case .settings: ("settings", nil)
        case .settingsWebsite(let website): ("settings_website", website)
        case .settingsWebsiteDomain(let website): ("settings_website_domain", website)
        case .settingsEpisodeTranslations(let website): ("settings_episode_translations", website)
        case .settingsTitleLanguageOrder(let website): ("settings_title_language_order", website)
        case .settingsShikimoriDomain: ("settings_shikimori_domain", nil)
        case .home(let website): ("home", website)
        case .show(let website): ("show", website)
        case .profile: ("profile", nil)
        case .signIn: ("sign_in", nil)
        case .episodeList(let website): ("episode_list", website)
        case .episodeTranslations(let website): ("episode_translations", website)
        case .translationQuality(let website): ("translation_quality", website)
        case .ongoingShows(let website): ("ongoing_shows", website)
        case .currentlyWatchingShows(let website): ("currently_watching_shows", website)
        case .seasonShows(let website): ("season_shows", website)
        case .topScoredShows(let website): ("top_scored_shows", website)
        case .mostPopularShows(let website): ("most_popular_shows", website)
        case .mostAnticipatedShows(let website): ("most_anticipated_shows", website)
        case .randomShows(let website): ("random_shows", website)
        case .showsByYear(let website): ("shows_by_year", website)
        case .studioShows(let website): ("studio_shows", website)
        }

      var parameters = ["screen": name]
      parameters["website"] = website?.rawValue
      return parameters
    }
  }

  enum Event {
    case screenView(Screen)
    case translationPlay(
      player: PlaybackPlayer,
      website: Website,
      translationLanguage: String?,
      translationKind: String?,
      videoHeight: Int,
    )
  }

  // MARK: Static Functions

  static func report(_ event: Event) {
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
