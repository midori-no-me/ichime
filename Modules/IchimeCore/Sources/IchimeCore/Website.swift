import Foundation
import IchimeSettings

public enum Website: String, CaseIterable {
  case anime365
  case hentai365

  // MARK: Computed Properties

  public var title: String {
    switch self {
    case .anime365: "Anime 365"
    case .hentai365: "Hentai 365"
    }
  }

  // MARK: Functions

  @MainActor
  public func baseURL(anime365: Anime365BaseURLRepository, hentai365: Hentai365BaseURLRepository) -> URL {
    switch self {
    case .anime365: anime365.baseURL
    case .hentai365: hentai365.baseURL
    }
  }
}
