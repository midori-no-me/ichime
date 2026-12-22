import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct Hentai365HomeView: View {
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
    let currentYear = AiringSeason.current().year
    let periods: [CatalogService.Period] = [.year(currentYear), .year(currentYear - 1)]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: LayoutSpacing.section) {
          RandomShowsSection(
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .hentai365,
              service: self.catalogService,
              showDetailsService: self.showDetailsService,
              episodeTranslationService: self.episodeTranslationService,
            )
          }

          TopScoredSection(
            website: .hentai365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )

          MostPopularSection(
            website: .hentai365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            episodeTranslationService: self.episodeTranslationService,
          )

          MostAnticipatedSection(
            website: .hentai365,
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
        .navigationTitle(.init(verbatim: "Hentai 365"))
        .navigationSubtitle(.init(verbatim: self.websiteBaseURLs.hentai365.host() ?? ""))
      #endif
      .onAppear {
        AnalyticsAppDelegate.reportScreenView(.home, website: .hentai365)
      }
    }
  }
}
