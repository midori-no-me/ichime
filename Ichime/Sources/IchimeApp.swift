import IchimeAuthSession
import IchimeLibrary
import IchimeOngoings
import IchimeSettings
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
        ongoingsService: OngoingsService(anime365BaseURLRepository: self.anime365BaseURLRepository),
      )
      .onChange(of: self.authSession.currentUser?.id, initial: true) { _, userID in
        self.analyticsAppDelegate.updateAnalyticsProfile(userID: userID)
      }
    }
  }
}
