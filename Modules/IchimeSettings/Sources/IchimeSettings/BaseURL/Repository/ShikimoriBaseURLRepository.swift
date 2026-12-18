import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class ShikimoriBaseURLRepository {
  // MARK: Static Properties

  nonisolated public static let defaultValue: URL = .init(string: "https://shikimori.io")!

  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "baseURLShikimori")
  private var baseURLString: String = ShikimoriBaseURLRepository.defaultValue.absoluteString

  // MARK: Computed Properties

  public var baseURL: URL { URL(string: self.baseURLString) ?? Self.defaultValue }

  // MARK: Functions

  public func update(_ baseURL: URL) { self.baseURLString = baseURL.absoluteString }
}
