import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct Anime365HomeView: View {
  // MARK: SwiftUI Properties

  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  #if os(iOS)
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  #endif
  @Environment(.authSession) private var authSession

  @Environment(\.myListSyncService) private var myListSyncService

  @State private var refreshRevision = 0

  // MARK: Computed Properties

  private var profileButton: ProfileButton {
    ProfileButton()
  }

  // MARK: Content Properties

  var body: some View {
    let currentSeason = AiringSeason.current()
    let nextSeason = currentSeason.shifted(by: 1)
    let periods: [CatalogService.Period] = [
      .season(currentSeason),
      .season(currentSeason.shifted(by: -1)),
    ]

    ScrollView(.vertical) {
      VStack(spacing: LayoutSpacing.section) {
        if self.authSession.currentUser != nil {
          CurrentlyWatchingSection()
        }

        OngoingsSection()

        ForEach(periods, id: \.self) { period in
          SeasonalSection(period: period)
        }

        TopScoredSection()

        MostPopularSection()

        UpcomingSeasonSection(season: nextSeason)

        MostAnticipatedSection()
      }
      .horizontalSafeAreaPadding()
      #if !os(tvOS)
        .safeAreaPadding(.bottom)
      #endif
      .id(self.refreshRevision)
    }
    .refreshable {
      withAnimation {
        self.refreshRevision += 1
      }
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
    .task {
      await self.myListSyncService.syncIfStale()
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.home(website: .anime365)))
    }
  }
}
