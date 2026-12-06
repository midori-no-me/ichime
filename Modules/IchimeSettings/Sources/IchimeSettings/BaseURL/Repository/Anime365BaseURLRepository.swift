import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class Anime365BaseURLRepository {
  static let defaultValue: URL = .init(string: "https://smotret-anime.app")!

  // Keep the string representation used by the previous AppStorage preference.
  @DefaultsKey(userDefaultsKey: "baseURLAnime365")
  private var baseURLString: String = Anime365BaseURLRepository.defaultValue.absoluteString

  public var baseURL: URL { URL(string: self.baseURLString) ?? Self.defaultValue }

  public func update(_ baseURL: URL) { self.baseURLString = baseURL.absoluteString }
}
