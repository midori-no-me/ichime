import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct Anime365HomeView: View {
  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  #if os(iOS)
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  #endif

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let anime365MarkAsWatchedRepository: MarkAsWatchedPreferenceRepository
  let hentai365MarkAsWatchedRepository: MarkAsWatchedPreferenceRepository
  let anime365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
  let hentai365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService

  // MARK: Computed Properties

  private var profileButton: ProfileButton {
    ProfileButton(
      anime365BaseURLRepository: self.anime365BaseURLRepository,
      hentai365BaseURLRepository: self.hentai365BaseURLRepository,
      shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
      preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
      anime365MarkAsWatchedRepository: self.anime365MarkAsWatchedRepository,
      hentai365MarkAsWatchedRepository: self.hentai365MarkAsWatchedRepository,
      anime365EpisodeTranslationRepository: self.anime365EpisodeTranslationRepository,
      hentai365EpisodeTranslationRepository: self.hentai365EpisodeTranslationRepository,
      authSession: self.authSession,
      selectedWebsite: self.$selectedWebsite,
    )
  }

  // MARK: Content Properties

  var body: some View {
    let currentSeason = AiringSeason.current()
    let nextSeason = currentSeason.shifted(by: 1)
    let periods: [CatalogService.Period] = [
      .season(currentSeason),
      .season(currentSeason.shifted(by: -1)),
    ]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: LayoutSpacing.section) {
          if self.authSession.currentUser != nil {
            CurrentlyWatchingSection(
              service: self.currentlyWatchingService,
              episodeTranslationService: self.episodeTranslationService,
            )
          }

          OngoingsSection(
            website: .anime365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .anime365,
              service: self.catalogService,
              showDetailsService: self.showDetailsService,
              episodeTranslationService: self.episodeTranslationService,
            )
          }

          TopScoredSection(
            website: .anime365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )

          MostPopularSection(
            website: .anime365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )

          UpcomingSeasonSection(
            season: nextSeason,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )

          MostAnticipatedSection(
            website: .anime365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )
        }
        .horizontalSafeAreaPadding()
        #if !os(tvOS)
          .safeAreaPadding(.bottom)
        #endif
      }
      #if os(tvOS)
        .homeProfileButton(self.profileButton)
      #else
        .toolbar {
          ToolbarItem {
            self.profileButton
          }
        }
        .navigationTitle(.init(verbatim: "Anime 365"))
        .navigationSubtitle(.init(verbatim: self.websiteBaseURLs.anime365.host() ?? ""))
      #endif
      .onAppear {
        AnalyticsAppDelegate.reportScreenView(.home, website: .anime365)
      }
    }
  }
}
