import Foundation
import IchimeAuthSession
import IchimeLibrary
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeUtils
import SwiftUI

@main
struct IchimeApp: App {
  // MARK: Static Properties

  private static let imageSession: URLSession = {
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
        authSession: self.authSession,
        currentlyWatchingService: CurrentlyWatchingService(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          authSession: self.authSession,
        ),
        showDetailsService: ShowDetailsService(
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          showService: self.showService,
        ),
        catalogService: CatalogService(
          shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
          showService: self.showService,
        ),
      )
      .asyncImageURLSession(Self.imageSession)
      .onChange(of: self.analyticsProfile, initial: true) { _, profile in
        self.analyticsAppDelegate.updateAnalyticsProfile(profile)
      }
    }
  }

  private var analyticsProfile: AnalyticsAppDelegate.Profile? {
    self.authSession.currentUser.map { .init(userID: $0.id, hasPremium: $0.isPremium) }
  }
}
