import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeSettings
import IchimeShow

@MainActor
public struct CurrentlyWatchingService {
  // MARK: Nested Types

  public struct Page: Sendable {
    public let episodes: [Episode]
    public let nextOffset: Int?
  }

  private enum LoadError: LocalizedError {
    case authenticationRequired
    case unexpectedSiteError(code: Int, message: String)
    case unexpectedSiteStatusCode(statusCode: Int)

    // MARK: Computed Properties

    var errorDescription: String? {
      switch self {
      case .authenticationRequired: String(localized: "Требуется авторизация.")
      case .unexpectedSiteError: String(localized: "Неожиданный ответ от сайта.")
      case .unexpectedSiteStatusCode: String(localized: "Неожиданный ответ от сайта.")
      }
    }

    var failureReason: String? {
      switch self {
      case .unexpectedSiteError(let code, let message): String(localized: "Ошибка API \(code): \(message)")
      case .unexpectedSiteStatusCode(let statusCode): String(localized: "Статус-код \(statusCode).")
      default: nil
      }
    }
  }

  // MARK: Properties

  private let pageSize = 12
  private let anime365BaseURLRepository: Anime365BaseURLRepository
  private let authSession: AuthSession

  // MARK: Lifecycle

  public init(anime365BaseURLRepository: Anime365BaseURLRepository, authSession: AuthSession) {
    self.anime365BaseURLRepository = anime365BaseURLRepository
    self.authSession = authSession
  }

  // MARK: Functions

  public func loadPage(offset: Int = 0) async throws -> Page {
    guard let accessToken = self.authSession.accessToken else {
      throw LoadError.authenticationRequired
    }

    let baseURL = self.anime365BaseURLRepository.baseURL
    let client = Client.anime365(baseURL: baseURL)
    let items: [Components.Schemas.WatchNextItem]

    switch try await client.getWatchNext(query: .init(accessToken: accessToken, limit: self.pageSize, offset: offset)) {
    case .ok(let payload):
      items = try payload.body.json.data
    case .forbidden:
      throw LoadError.authenticationRequired
    case .undocumented(let statusCode, _):
      throw LoadError.unexpectedSiteStatusCode(statusCode: statusCode)
    }

    let episodes = items.map { item in
      Episode(
        id: item.episode.id,
        showID: item.series.id,
        showTitle: ShowTitle(ComposedSeriesTitle(item.series.title)),
        posterURL: item.series.posterUrl,
        label: item.episode.episodeFull,
      )
    }

    return Page(episodes: episodes, nextOffset: items.count == self.pageSize ? offset + items.count : nil)
  }
}
