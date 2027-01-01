import IchimeAnalytics
import IchimeCore
import IchimeLibrary
import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct Hentai365HomeView: View {
  // MARK: SwiftUI Properties

  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  #if os(iOS)
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  #endif

  @Environment(\.myListSyncService) private var myListSyncService
  @Environment(ShikimoriAuthModel.self) private var shikimoriAuthModel

  @State private var refreshRevision = 0

  // MARK: Computed Properties

  private var profileButton: ProfileButton {
    ProfileButton()
  }

  // MARK: Content Properties

  var body: some View {
    let currentYear = AiringSeason.current().year
    let periods: [CatalogService.Period] = [.year(currentYear), .year(currentYear - 1)]
    let isSignedInToShikimori = self.shikimoriAuthModel.accountName != nil

    ScrollView(.vertical) {
      VStack(spacing: LayoutSpacing.section) {
        RecentVideosSection()

        if isSignedInToShikimori {
          RandomShowsSection()
        }

        ForEach(periods, id: \.self) { period in
          SeasonalSection(period: period)
        }

        TopScoredSection()

        if isSignedInToShikimori {
          MostPopularSection()
          MostAnticipatedSection()
        }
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
      .navigationTitle(.init(verbatim: "Hentai 365"))
      .navigationSubtitle(.init(verbatim: self.websiteBaseURLs.hentai365.host() ?? ""))
    #endif
    .task {
      await self.myListSyncService.syncIfStale()
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.home(website: .hentai365)))
    }
  }
}
