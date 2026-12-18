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
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService
  let showDetailsService: ShowDetailsService
  let catalogService: CatalogService

  #if os(tvOS)
    private let spacing: CGFloat = 32
  #else
    private let spacing: CGFloat = 24
  #endif

  // MARK: Computed Properties

  private var profileButton: ProfileButton {
    ProfileButton(
      anime365BaseURLRepository: self.anime365BaseURLRepository,
      hentai365BaseURLRepository: self.hentai365BaseURLRepository,
      shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
      preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
      authSession: self.authSession,
      selectedWebsite: self.$selectedWebsite,
    )
  }

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.anime365BaseURLRepository.baseURL
    let shikimoriBaseURL = self.shikimoriBaseURLRepository.baseURL

    let preferredTitleLanguage = self.preferredTitleLanguageRepository.get()

    let currentSeason = AiringSeason.current()
    let nextSeason = currentSeason.shifted(by: 1)
    let periods: [CatalogService.Period] = [
      .season(currentSeason),
      .season(currentSeason.shifted(by: -1)),
    ]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: self.spacing) {
          if self.authSession.currentUser != nil {
            CurrentlyWatchingSection(
              service: self.currentlyWatchingService,
              preferredTitleLanguage: preferredTitleLanguage,
            )
            .id(baseURL)
          }

          OngoingsSection(
            website: .anime365,
            baseURL: baseURL,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(baseURL)

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .anime365,
              baseURL: baseURL,
              service: self.catalogService,
              showDetailsService: self.showDetailsService,
              preferredTitleLanguage: preferredTitleLanguage,
            )
            .id(baseURL)
          }

          TopScoredSection(
            website: .anime365,
            baseURL: baseURL,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(baseURL)

          MostPopularSection(
            website: .anime365,
            baseURL: baseURL,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(shikimoriBaseURL)
          .id(baseURL)

          ShowCatalogSection(
            title: LocalizedStringKey(nextSeason.cardLabel),
            website: .anime365,
            baseURL: baseURL,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
            showsSeasonOnCards: false,
          ) { offset in
            let page = try await self.catalogService.loadUpcomingSeason(
              baseURL: baseURL,
              season: nextSeason,
              offset: offset,
            )
            return (page.shows, page.nextOffset)
          }
          .id(nextSeason)
          .id(shikimoriBaseURL)
          .id(baseURL)

          MostAnticipatedSection(
            website: .anime365,
            baseURL: baseURL,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(shikimoriBaseURL)
          .id(baseURL)
        }
        .horizontalSafeAreaPadding()
      }
      #if os(iOS)
        .toolbar {
          ToolbarItem {
            self.profileButton
          }
        }
        .navigationTitle(.init(verbatim: "Anime 365"))
        .navigationSubtitle(.init(verbatim: baseURL.host() ?? ""))
      #elseif os(tvOS)
        .homeProfileButton(self.profileButton)
      #endif
      .onAppear {
        AnalyticsAppDelegate.reportScreenView(.home, website: .anime365)
      }
    }
  }
}
