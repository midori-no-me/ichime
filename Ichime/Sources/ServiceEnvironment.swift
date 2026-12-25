import IchimeLibrary
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

extension EnvironmentValues {
  @Entry private var injectedCurrentlyWatchingService: CurrentlyWatchingService?
  @Entry private var injectedShowDetailsService: ShowDetailsService?
  @Entry private var injectedEpisodeTranslationService: EpisodeTranslationService?
  @Entry private var injectedCatalogService: CatalogService?

  var currentlyWatchingService: CurrentlyWatchingService {
    get { Self.require(self.injectedCurrentlyWatchingService) }
    set { self.injectedCurrentlyWatchingService = newValue }
  }

  var showDetailsService: ShowDetailsService {
    get { Self.require(self.injectedShowDetailsService) }
    set { self.injectedShowDetailsService = newValue }
  }

  var episodeTranslationService: EpisodeTranslationService {
    get { Self.require(self.injectedEpisodeTranslationService) }
    set { self.injectedEpisodeTranslationService = newValue }
  }

  var catalogService: CatalogService {
    get { Self.require(self.injectedCatalogService) }
    set { self.injectedCatalogService = newValue }
  }

  private static func require<Service>(_ service: Service?) -> Service {
    guard let service else {
      preconditionFailure("Missing \(Service.self) in the SwiftUI environment")
    }
    return service
  }
}
