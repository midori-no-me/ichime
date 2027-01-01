import IchimeCore

public enum Screen {
  case settings
  case settingsWebsite(website: Website)
  case settingsWebsiteDomain(website: Website)
  case settingsEpisodeTranslations(website: Website)
  case settingsTitleLanguageOrder(website: Website)
  case settingsShikimori
  case settingsShikimoriDetails
  case settingsShikimoriDomain
  case settingsImageThumbnails
  case home(website: Website)
  case myList(website: Website)
  case calendar
  case search(website: Website)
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
  case recentVideos(website: Website)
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
      case .settingsShikimori: ("settings_shikimori", nil)
      case .settingsShikimoriDetails: ("settings_shikimori_details", nil)
      case .settingsShikimoriDomain: ("settings_shikimori_domain", nil)
      case .settingsImageThumbnails: ("settings_image_thumbnails", nil)
      case .home(let website): ("home", website)
      case .myList(let website): ("my_list", website)
      case .calendar: ("calendar", nil)
      case .search(let website): ("search", website)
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
      case .recentVideos(let website): ("recent_videos", website)
      case .showsByYear(let website): ("shows_by_year", website)
      case .studioShows(let website): ("studio_shows", website)
      }

    var parameters = ["screen": name]
    parameters["website"] = website?.rawValue
    return parameters
  }
}
