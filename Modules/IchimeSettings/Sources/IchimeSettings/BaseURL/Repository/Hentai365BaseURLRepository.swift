import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class Hentai365BaseURLRepository {
  static let defaultValue: URL = .init(string: "https://hentai365.org")!

  // Keep the string representation used by the previous AppStorage preference.
  @DefaultsKey(userDefaultsKey: "baseURLHentai365")
  private var baseURLString: String = Hentai365BaseURLRepository.defaultValue.absoluteString

  public var baseURL: URL { URL(string: self.baseURLString) ?? Self.defaultValue }

  public func update(_ baseURL: URL) { self.baseURLString = baseURL.absoluteString }
}
