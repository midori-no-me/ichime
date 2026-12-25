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
          case .currentlyWatching:
            CurrentlyWatchingFeed { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .mostAnticipated:
            MostAnticipatedFeed { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .mostPopular:
            MostPopularFeed { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .ongoings:
            OngoingsFeed { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .random:
            RandomShowsFeed { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .recentVideos:
            RecentVideosFeed { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .seasonal(let period):
            SeasonalFeed(period: period) { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .topScored:
            TopScoredFeed { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          case .upcomingSeason(let season):
            UpcomingSeasonFeed(season: season) { configuration in
              PaginatedShowCardGrid(configuration: configuration)
            }
          }
        }
    }
    .environment(\.appNavigationPath, self.$path)
  }
}

extension EnvironmentValues {
  @Entry var appNavigationPath: Binding<[AppRoute]> = .constant([])
}
