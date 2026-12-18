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
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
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
    let baseURL = self.hentai365BaseURLRepository.baseURL
    let shikimoriBaseURL = self.shikimoriBaseURLRepository.baseURL

    let preferredTitleLanguage = self.preferredTitleLanguageRepository.get()

    let currentYear = AiringSeason.current().year
    let periods: [CatalogService.Period] = [.year(currentYear), .year(currentYear - 1)]

    NavigationStack {
      ScrollView(.vertical) {
        VStack(spacing: self.spacing) {
          ShowCatalogSection(
            title: "Случайные",
            website: .hentai365,
            baseURL: baseURL,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          ) { _ in
            let page = try await self.catalogService.loadRandom(baseURL: baseURL)
            return (page.shows, page.nextOffset)
          }
          .id(shikimoriBaseURL)
          .id(baseURL)

          ForEach(periods, id: \.self) { period in
            SeasonalSection(
              period: period,
              website: .hentai365,
              baseURL: baseURL,
              service: self.catalogService,
              showDetailsService: self.showDetailsService,
              preferredTitleLanguage: preferredTitleLanguage,
            )
            .id(baseURL)
          }

          TopScoredSection(
            website: .hentai365,
            baseURL: baseURL,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(baseURL)

          MostPopularSection(
            website: .hentai365,
            baseURL: baseURL,
            service: self.catalogService,
            showDetailsService: self.showDetailsService,
            preferredTitleLanguage: preferredTitleLanguage,
          )
          .id(shikimoriBaseURL)
          .id(baseURL)

          MostAnticipatedSection(
            website: .hentai365,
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
