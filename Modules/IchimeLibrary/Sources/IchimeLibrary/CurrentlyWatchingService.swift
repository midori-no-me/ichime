import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeSettings
import IchimeShow
import IchimeUtils

@MainActor
public struct CurrentlyWatchingService {
  // MARK: Nested Types

  public struct Page: Sendable {
    public let episodes: [Episode]
    public let nextOffset: Int?
  }

  public enum LoadError: LocalizedError {
    case authenticationRequired

    // MARK: Computed Properties

    public var errorDescription: String? {
      switch self {
      case .authenticationRequired: String(localized: "Требуется авторизация.")
      }
    }
  }

  private struct UnexpectedStatusCode: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданный статус-код.") }
    var failureReason: String? { String(localized: "Статус-код \(self.code).") }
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
    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
    let items: [Components.Schemas.WatchNextItem]

    switch try await client.getWatchNext(query: .init(accessToken: accessToken, limit: self.pageSize, offset: offset)) {
    case .ok(let payload):
      items = try payload.body.json.data
    case .forbidden:
      throw LoadError.authenticationRequired
    case .undocumented(let statusCode, _):
      throw UnexpectedStatusCode(code: statusCode)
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
