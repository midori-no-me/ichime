import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class Hentai365BaseURLRepository {
  // MARK: Static Properties

  nonisolated public static let defaultValue: URL = .init(string: "https://hentai365.org")!

  // MARK: Properties

  // Keep the string representation used by the previous AppStorage preference.
  @DefaultsKey(userDefaultsKey: "baseURLHentai365")
  private var baseURLString: String = Hentai365BaseURLRepository.defaultValue.absoluteString

  // MARK: Computed Properties

  public var baseURL: URL { URL(string: self.baseURLString) ?? Self.defaultValue }

  // MARK: Functions

  public func update(_ baseURL: URL) { self.baseURLString = baseURL.absoluteString }
}
