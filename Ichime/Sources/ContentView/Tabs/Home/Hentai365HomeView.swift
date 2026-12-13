import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct Hentai365HomeView: View {
  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let showDetailsService: ShowDetailsService
  let showSeasonalService: ShowSeasonalService
  let topScoredService: TopScoredService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.hentai365BaseURLRepository.baseURL

    let preferredTitleLanguage = self.preferredTitleLanguageRepository.get()

    let currentYear = AiringSeason.current().year
    let periods: [ShowSeasonalService.Period] = [.year(currentYear), .year(currentYear - 1)]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: 24) {
          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .hentai365,
              baseURL: baseURL,
              service: self.showSeasonalService,
              showDetailsService: self.showDetailsService,
              preferredTitleLanguage: preferredTitleLanguage,
            )
            .id(baseURL)
          }

          TopScoredSection(
            website: .hentai365,
            baseURL: baseURL,
            service: self.topScoredService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(baseURL)

          SeasonalSection(
            period: .year(currentYear + 1),
            website: .hentai365,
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
      .navigationTitle(.init(verbatim: "Hentai 365"))
      .navigationSubtitle(.init(verbatim: baseURL.host() ?? ""))
      .onAppear {
        AnalyticsAppDelegate.reportScreenView(.home, website: .hentai365)
      }
    }
  }
}
