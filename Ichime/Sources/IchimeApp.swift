import IchimeAuthSession
import IchimeLibrary
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

@main
struct IchimeApp: App {
  // MARK: SwiftUI Properties

  @UIApplicationDelegateAdaptor(AnalyticsAppDelegate.self) private var analyticsAppDelegate
  @State private var authSession = AuthSession.animated()

  // MARK: Properties

  private let anime365BaseURLRepository: Anime365BaseURLRepository = .init()
  private let hentai365BaseURLRepository: Hentai365BaseURLRepository = .init()
  private let preferredTitleLanguageRepository: PreferredTitleLanguageRepository = .init()
  private let showService = ShowService()

  // MARK: Computed Properties

  var body: some Scene {
    WindowGroup {
      ContentView(
        anime365BaseURLRepository: self.anime365BaseURLRepository,
        hentai365BaseURLRepository: self.hentai365BaseURLRepository,
        preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
        authSession: self.authSession,
        currentlyWatchingService: CurrentlyWatchingService(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          authSession: self.authSession,
        ),
        ongoingsService: OngoingsService(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          showService: self.showService,
        ),
        showDetailsService: ShowDetailsService(showService: self.showService),
        showSeasonalService: ShowSeasonalService(showService: self.showService),
        topScoredService: TopScoredService(showService: self.showService),
      )
      .onChange(of: self.analyticsProfile, initial: true) { _, profile in
        self.analyticsAppDelegate.updateAnalyticsProfile(profile)
      }
    }
  }

  private var analyticsProfile: AnalyticsAppDelegate.Profile? {
    self.authSession.currentUser.map { .init(userID: $0.id, hasPremium: $0.isPremium) }
  }
}
