import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct Anime365HomeView: View {
  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService
  let ongoingsService: OngoingsService
  let showDetailsService: ShowDetailsService
  let showSeasonalService: ShowSeasonalService
  let topScoredService: TopScoredService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.anime365BaseURLRepository.baseURL

    let preferredTitleLanguage = self.preferredTitleLanguageRepository.get()

    let currentSeason = AiringSeason.current()
    let periods: [ShowSeasonalService.Period] = [
      .season(currentSeason),
      .season(currentSeason.shifted(by: -1)),
    ]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: 24) {
          if self.authSession.currentUser != nil {
            CurrentlyWatchingSection(
              service: self.currentlyWatchingService,
              preferredTitleLanguage: preferredTitleLanguage,
            )
            .id(baseURL)
          }

          OngoingsSection(
            baseURL: baseURL,
            service: self.ongoingsService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(baseURL)

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .anime365,
              baseURL: baseURL,
              service: self.showSeasonalService,
              showDetailsService: self.showDetailsService,
              preferredTitleLanguage: preferredTitleLanguage,
            )
            .id(baseURL)
          }

          TopScoredSection(
            website: .anime365,
            baseURL: baseURL,
            service: self.topScoredService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(baseURL)

          SeasonalSection(
            period: .season(currentSeason.shifted(by: 1)),
            website: .anime365,
            baseURL: baseURL,
            service: self.showSeasonalService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(baseURL)
        }
        .safeAreaPadding(.horizontal)
      }
      .toolbar {
        ToolbarItem {
          ProfileButton(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
            authSession: self.authSession,
            selectedWebsite: self.$selectedWebsite,
          )
        }
      }
      .navigationTitle(.init(verbatim: "Anime 365"))
      .navigationSubtitle(.init(verbatim: baseURL.host() ?? ""))
      .onAppear {
        AnalyticsAppDelegate.reportScreenView(.home, website: .anime365)
      }
    }
  }
}
