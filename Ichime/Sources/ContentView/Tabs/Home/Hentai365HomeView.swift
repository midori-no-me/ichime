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

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.shikimoriBaseURL) private var shikimoriBaseURL

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let showDetailsService: ShowDetailsService
  let catalogService: CatalogService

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
    let baseURL = self.websiteBaseURLs.hentai365

    let currentYear = AiringSeason.current().year
    let periods: [CatalogService.Period] = [.year(currentYear), .year(currentYear - 1)]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: LayoutSpacing.section) {
          ShowCatalogSection(
            title: "Случайные",
            website: .hentai365,
            showDetailsService: self.showDetailsService,
          ) { _ in
            let page = try await self.catalogService.loadRandom(baseURL: baseURL)
            return (page.shows, page.nextOffset)
          }
          .id(self.shikimoriBaseURL)
          .id(baseURL)

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .hentai365,
              service: self.catalogService,
              showDetailsService: self.showDetailsService,
            )
            .id(baseURL)
          }

          TopScoredSection(
            website: .hentai365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
          )
          .id(baseURL)

          MostPopularSection(
            website: .hentai365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
          )
          .id(self.shikimoriBaseURL)
          .id(baseURL)

          MostAnticipatedSection(
            website: .hentai365,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
          )
          .id(self.shikimoriBaseURL)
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
        .navigationTitle(.init(verbatim: "Hentai 365"))
        .navigationSubtitle(.init(verbatim: baseURL.host() ?? ""))
      #elseif os(tvOS)
        .homeProfileButton(self.profileButton)
      #endif
      .onAppear {
        AnalyticsAppDelegate.reportScreenView(.home, website: .hentai365)
      }
    }
  }
}
