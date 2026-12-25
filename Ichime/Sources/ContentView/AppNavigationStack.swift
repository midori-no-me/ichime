import IchimeShow
import IchimeShowCatalog
import SwiftUI

enum AppRoute: Hashable {
  case show(id: Int, title: ShowTitle? = nil)
  case studio(id: Int, name: String)
  case episodes([Show.Episode], title: ShowTitle)
  case currentlyWatching
  case mostAnticipated
  case mostPopular
  case ongoings
  case random
  case recentVideos
  case seasonal(CatalogService.Period)
  case topScored
  case upcomingSeason(AiringSeason)
}

struct AppNavigationStack<Content: View>: View {
  // MARK: SwiftUI Properties

  @Binding var path: [AppRoute]

  // MARK: Properties

  @ViewBuilder let content: () -> Content

  // MARK: Content Properties

  var body: some View {
    NavigationStack(path: self.$path) {
      self.content()
        .navigationDestination(for: AppRoute.self) { route in
          switch route {
          case .show(let id, let title):
            ShowDetailView(showID: id, title: title)
          case .studio(let id, let name):
            StudioShowsView(studioID: id, studioName: name)
          case .episodes(let episodes, let title):
            EpisodeListView(episodes: episodes, title: title)
          case .currentlyWatching: CurrentlyWatchingSection(showsGrid: true)
          case .mostAnticipated: MostAnticipatedSection(showsGrid: true)
          case .mostPopular: MostPopularSection(showsGrid: true)
          case .ongoings: OngoingsSection(showsGrid: true)
          case .random: RandomShowsSection(showsGrid: true)
          case .recentVideos: RecentVideosSection(showsGrid: true)
          case .seasonal(let period): SeasonalSection(showsGrid: true, period: period)
          case .topScored: TopScoredSection(showsGrid: true)
          case .upcomingSeason(let season): UpcomingSeasonSection(showsGrid: true, season: season)
          }
        }
    }
  }
}
