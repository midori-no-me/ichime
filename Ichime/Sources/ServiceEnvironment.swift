import IchimeLibrary
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

protocol EnvironmentService {
  static var environmentKeyPath: WritableKeyPath<EnvironmentValues, Self?> { get }
}

extension Environment {
  init(_ service: Value.Type) where Value: EnvironmentService {
    self.init(\.[requiredService: service.environmentKeyPath])
  }
}

extension View {
  func environment<Service: EnvironmentService>(_ service: Service) -> some View {
    self.environment(Service.environmentKeyPath, service)
  }
}

extension EnvironmentValues {
  @Entry fileprivate var currentlyWatchingService: CurrentlyWatchingService?
  @Entry fileprivate var showDetailsService: ShowDetailsService?
  @Entry fileprivate var episodeTranslationService: EpisodeTranslationService?
  @Entry fileprivate var catalogService: CatalogService?

  fileprivate subscript<Service>(requiredService keyPath: KeyPath<Self, Service?>) -> Service {
    guard let service = self[keyPath: keyPath] else {
      preconditionFailure("Missing \(Service.self) in the SwiftUI environment")
    }
    return service
  }
}

extension CurrentlyWatchingService: EnvironmentService {
  nonisolated static var environmentKeyPath: WritableKeyPath<EnvironmentValues, Self?> { \.currentlyWatchingService }
}

extension ShowDetailsService: EnvironmentService {
  nonisolated static var environmentKeyPath: WritableKeyPath<EnvironmentValues, Self?> { \.showDetailsService }
}

extension EpisodeTranslationService: EnvironmentService {
  nonisolated static var environmentKeyPath: WritableKeyPath<EnvironmentValues, Self?> { \.episodeTranslationService }
}

extension CatalogService: EnvironmentService {
  nonisolated static var environmentKeyPath: WritableKeyPath<EnvironmentValues, Self?> { \.catalogService }
}
