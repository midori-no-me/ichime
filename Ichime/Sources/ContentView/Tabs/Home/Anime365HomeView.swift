import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct Anime365HomeView: View {
  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  #if os(iOS)
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  #endif
  @Environment(AuthSession.self) private var authSession

  // MARK: Computed Properties

  private var profileButton: ProfileButton {
    ProfileButton(selectedWebsite: self.$selectedWebsite)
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
            CurrentlyWatchingSection()
          }

          OngoingsSection(website: .anime365)

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .anime365,
            )
          }

          TopScoredSection(website: .anime365)

          MostPopularSection(website: .anime365)

          UpcomingSeasonSection(season: nextSeason)

          MostAnticipatedSection(website: .anime365)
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
        self.reportAnalyticsEvent(.screenView(.home(website: .anime365)))
      }
    }
  }
}
