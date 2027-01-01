import Foundation
import IchimeAnalytics
import IchimeAuthSession
import IchimeLibrary
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import IchimeUtils
import Network
import SwiftData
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
  @State private var authSession: AuthSession
  @State private var shikimoriAuthModel: ShikimoriAuthModel
  @State private var anime365BaseURLRepository: Anime365BaseURLRepository
  @State private var hentai365BaseURLRepository = Hentai365BaseURLRepository()
  @State private var shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  @State private var playbackPlayerRepository = PlaybackPlayerRepository()
  @State private var imageQualityPreferenceRepository = ImageQualityPreferenceRepository()
  @State private var websitePreferences = WebsitePreferences()
  @State private var networkState: NetworkState = .unknown

  // MARK: Properties

  private let myListSyncService: MyListSyncService
  private let currentlyWatchingService: CurrentlyWatchingService
  private let showDetailsService: ShowDetailsService
  private let episodeTranslationService: EpisodeTranslationService
  private let catalogService: CatalogService

  // MARK: Computed Properties

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environment(self.authSession)
        .environment(self.shikimoriAuthModel)
        .environment(self.myListSyncService)
        .environment(self.currentlyWatchingService)
        .environment(self.showDetailsService)
        .environment(self.episodeTranslationService)
        .environment(self.catalogService)
        .environment(self.anime365BaseURLRepository)
        .environment(self.hentai365BaseURLRepository)
        .environment(self.shikimoriBaseURLRepository)
        .environment(self.websitePreferences)
        .analytics(profile: self.analyticsProfile)
        .videoPlayback(urlSession: Self.mediaSession)
        .environment(self.playbackPlayerRepository)
        .environment(self.imageQualityPreferenceRepository)
        .asyncImageURLSession(Self.mediaSession)
        .environment(\.networkState, self.networkState)
        .task {
          for await path in NWPathMonitor() {
            self.networkState = NetworkState(path: path)
          }
        }
        .task(id: self.myListSyncService.isStorageReady ? self.authSession.sessionID : nil) {
          if self.myListSyncService.isStorageReady {
            try? await self.myListSyncService.sync()
          }
        }
        .onChange(of: self.authSession.currentUser?.id, initial: true) { previousUserID, userID in
          if userID == nil || previousUserID != userID {
            self.websitePreferences.anime365.pendingWatchedConfirmation.entry = nil
            self.websitePreferences.hentai365.pendingWatchedConfirmation.entry = nil
          }
        }
    }
    .modelContainer(for: MyListRecord.self) { result in
      Task { @MainActor in
        self.myListSyncService.setUpStorage(result)
      }
    }
  }

  private var analyticsProfile: AnalyticsProfile? {
    self.authSession.currentUser.map { .init(userID: $0.id, hasPremium: $0.isPremium) }
  }

  // MARK: Lifecycle

  init() {
    let authSession = AuthSession.animated()
    let anime365BaseURLRepository = Anime365BaseURLRepository()
    let shikimoriBaseURLRepository = ShikimoriBaseURLRepository()
    let shikimoriAuthService = ShikimoriAuthService(
      clientID: Bundle.main.object(forInfoDictionaryKey: "ShikimoriOAuthClientID") as? String ?? ""
    ) { update in
      withAnimation {
        update()
      }
    }
    self.authSession = authSession
    self.shikimoriAuthModel = ShikimoriAuthModel(
      service: shikimoriAuthService,
      baseURLRepository: shikimoriBaseURLRepository,
    )
    self.anime365BaseURLRepository = anime365BaseURLRepository
    self.shikimoriBaseURLRepository = shikimoriBaseURLRepository
    let showService = ShowService()
    self.myListSyncService = MyListSyncService(
      anime365BaseURLRepository: anime365BaseURLRepository,
      authSession: authSession,
    )
    self.currentlyWatchingService = CurrentlyWatchingService(
      anime365BaseURLRepository: anime365BaseURLRepository,
      authSession: authSession,
    )
    self.showDetailsService = ShowDetailsService(
      shikimoriBaseURLRepository: shikimoriBaseURLRepository,
      shikimoriAuthService: shikimoriAuthService,
      showService: showService,
    )
    self.episodeTranslationService = EpisodeTranslationService(authSession: authSession)
    self.catalogService = CatalogService(
      shikimoriBaseURLRepository: shikimoriBaseURLRepository,
      shikimoriAuthService: shikimoriAuthService,
      showService: showService,
    )
  }
}
