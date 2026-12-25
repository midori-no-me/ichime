import IchimeAnalytics
import IchimeCore
import IchimeShow
import IchimeShowCatalog
import SwiftUI

struct Hentai365HomeView: View {
  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  #if os(iOS)
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  #endif

  // MARK: Computed Properties

  private var profileButton: ProfileButton {
    ProfileButton(selectedWebsite: self.$selectedWebsite)
  }

  // MARK: Content Properties

  var body: some View {
    let currentYear = AiringSeason.current().year
    let periods: [CatalogService.Period] = [.year(currentYear), .year(currentYear - 1)]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: LayoutSpacing.section) {
          RecentVideosSection()

          RandomShowsSection()

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .hentai365,
            )
          }

          TopScoredSection(website: .hentai365)

          MostPopularSection(website: .hentai365)

          MostAnticipatedSection(website: .hentai365)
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
