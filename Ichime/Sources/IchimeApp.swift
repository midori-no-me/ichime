import Foundation
import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import IchimeUtils
import SwiftUI
import VideoPlaybackKit

@main
struct IchimeApp: App {
  // MARK: Static Properties

  private static let mediaSession: URLSession = {
    let configuration = URLSessionConfiguration.default
    configuration.httpAdditionalHeaders = ["User-Agent": AppInfo.userAgent]
    return URLSession(configuration: configuration)
  }()

  // MARK: SwiftUI Properties

  @UIApplicationDelegateAdaptor(AnalyticsAppDelegate.self) private var analyticsAppDelegate
  @State private var authSession = AuthSession.animated()
  @State private var anime365BaseURLRepository = Anime365BaseURLRepository()
  @State private var hentai365BaseURLRepository = Hentai365BaseURLRepository()
  @State private var shikimoriBaseURLRepository = ShikimoriBaseURLRepository()
  @State private var preferredTitleLanguageRepository = PreferredTitleLanguageRepository()
  @State private var playbackPlayerRepository = PlaybackPlayerRepository()
  @State private var anime365PendingWatchedConfirmationRepository = PendingWatchedConfirmationRepository(
    websiteID: Website.anime365.rawValue
  )
  @State private var hentai365PendingWatchedConfirmationRepository = PendingWatchedConfirmationRepository(
    websiteID: Website.hentai365.rawValue
  )
  @State private var anime365MarkAsWatchedRepository = MarkAsWatchedPreferenceRepository(
    websiteID: Website.anime365.rawValue,
    defaultValue: .automatic,
  )
  @State private var hentai365MarkAsWatchedRepository = MarkAsWatchedPreferenceRepository(
    websiteID: Website.hentai365.rawValue,
    defaultValue: .never,
  )
  @State private var anime365EpisodeTranslationRepository = EpisodeTranslationPreferencesRepository(
    websiteID: Website.anime365.rawValue
  )
  @State private var hentai365EpisodeTranslationRepository = EpisodeTranslationPreferencesRepository(
    websiteID: Website.hentai365.rawValue
  )

  // MARK: Properties

  private let showService = ShowService()

  // MARK: Computed Properties

  var body: some Scene {
    WindowGroup {
      ContentView(
        anime365BaseURLRepository: self.anime365BaseURLRepository,
        hentai365BaseURLRepository: self.hentai365BaseURLRepository,
        shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
        preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
        anime365MarkAsWatchedRepository: self.anime365MarkAsWatchedRepository,
        hentai365MarkAsWatchedRepository: self.hentai365MarkAsWatchedRepository,
        anime365EpisodeTranslationRepository: self.anime365EpisodeTranslationRepository,
        hentai365EpisodeTranslationRepository: self.hentai365EpisodeTranslationRepository,
        anime365PendingWatchedConfirmationRepository: self.anime365PendingWatchedConfirmationRepository,
        hentai365PendingWatchedConfirmationRepository: self.hentai365PendingWatchedConfirmationRepository,
        authSession: self.authSession,
        currentlyWatchingService: CurrentlyWatchingService(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          authSession: self.authSession,
        ),
        showDetailsService: ShowDetailsService(
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          showService: self.showService,
        ),
        episodeTranslationService: EpisodeTranslationService(authSession: self.authSession),
        catalogService: CatalogService(
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          showService: self.showService,
        ),
      )
      .videoPlayback(urlSession: Self.mediaSession)
      .environment(self.playbackPlayerRepository)
      .asyncImageURLSession(Self.mediaSession)
      .onChange(of: self.authSession.currentUser?.id, initial: true) { previousUserID, userID in
        if userID == nil || previousUserID != userID {
          self.anime365PendingWatchedConfirmationRepository.entry = nil
          self.hentai365PendingWatchedConfirmationRepository.entry = nil
        }
      }
      .onChange(of: self.analyticsProfile, initial: true) { _, profile in
        self.analyticsAppDelegate.updateAnalyticsProfile(profile)
      }
    }
  }

  private var analyticsProfile: AnalyticsAppDelegate.Profile? {
    self.authSession.currentUser.map { .init(userID: $0.id, hasPremium: $0.isPremium) }
  }
}
