import IchimeAnalytics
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

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent

  #if os(iOS)
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  #endif

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let anime365Preferences: WebsitePreferences
  let hentai365Preferences: WebsitePreferences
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
      anime365Preferences: self.anime365Preferences,
      hentai365Preferences: self.hentai365Preferences,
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
          RecentVideosSection(episodeTranslationService: self.episodeTranslationService)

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
        self.reportAnalyticsEvent(.screenView(.home(website: .hentai365)))
      }
    }
  }
}
