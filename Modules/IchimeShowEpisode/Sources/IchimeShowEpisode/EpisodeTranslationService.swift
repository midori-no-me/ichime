import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeSettings
import IchimeShow

public struct EpisodeTranslationService: Sendable {
  // MARK: Nested Types

  public enum PlaybackError: LocalizedError {
    case authenticationRequired

    // MARK: Computed Properties

    public var errorDescription: String? { String(localized: "Требуется авторизация.") }
  }

  public enum MarkWatchedError: LocalizedError {
    case authenticationRequired

    // MARK: Computed Properties

    public var errorDescription: String? { String(localized: "Требуется авторизация.") }
  }

  private struct UnexpectedAPIErrorCode: LocalizedError {
    // MARK: Properties

    let code: Int
    let message: String

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданную ошибку из API.") }
    var failureReason: String? { String(localized: "Ошибка \(self.code): \(self.message)") }
  }

  private struct UnexpectedStatusCode: LocalizedError {
    // MARK: Properties

    let code: Int

    // MARK: Computed Properties

    var errorDescription: String? { String(localized: "Anime 365 вернул неожиданный статус-код.") }
    var failureReason: String? { String(localized: "Статус-код \(self.code).") }
  }

  // MARK: Properties

  private let authSession: AuthSession

  // MARK: Lifecycle

  public init(authSession: AuthSession) {
    self.authSession = authSession
  }

  // MARK: Functions

  @MainActor
  public func markWatched(translationID: Int, baseURL: URL) async throws {
    guard let accessToken = self.authSession.accessToken else { throw MarkWatchedError.authenticationRequired }

    let client = Client.anime365(baseURL: baseURL)
    switch try await client.markTranslationWatched(
      path: .init(id: translationID),
      query: .init(accessToken: accessToken)
    ) {
    case .ok:
      return
    case .forbidden:
      throw MarkWatchedError.authenticationRequired
    case .undocumented(let statusCode, _):
      throw UnexpectedStatusCode(code: statusCode)
    }
  }

  @MainActor
  public func playback(
    translationID: Int,
    baseURL: URL,
  ) async throws -> EpisodeTranslationPlayback {
    guard let accessToken = self.authSession.accessToken else { throw PlaybackError.authenticationRequired }

    let client = Client.anime365(baseURL: baseURL)
    let response = try await client.getTranslationEmbed(
      path: .init(id: translationID),
      query: .init(accessToken: accessToken),
    )

    switch response {
    case .ok(let payload):
      switch try payload.body.json {
      case .GetTranslationEmbedResponseBody(let body):
        return EpisodeTranslationPlayback(body.data, baseURL: baseURL)
      case .ErrorResponseBody(let body):
        let error = body.error
        if error.code == 403 {
          throw PlaybackError.authenticationRequired
        }
        throw UnexpectedAPIErrorCode(code: error.code, message: error.message)
      }
    case .undocumented(let statusCode, _):
      throw UnexpectedStatusCode(code: statusCode)
    }
  }

  public func metadata(for translation: EpisodeTranslation, baseURL: URL) async -> EpisodeTranslationMetadata? {
    let episodeService = EpisodeService()
    let fields: Set<EpisodeService.Field> = [.label, .title, .seriesID]

    if let seriesID = translation.seriesID {
      async let episode = try? episodeService.get(id: translation.episodeID, baseURL: baseURL, fields: fields)
      async let show = self.playbackShow(id: seriesID, baseURL: baseURL)
      return await EpisodeTranslationMetadata(episode: episode, show: show)
    }

    let episode = try? await episodeService.get(id: translation.episodeID, baseURL: baseURL, fields: fields)
    let show: Show?
    if let seriesID = episode?.seriesID {
      show = await self.playbackShow(id: seriesID, baseURL: baseURL)
    }
    else {
      show = nil
    }
    return EpisodeTranslationMetadata(episode: episode, show: show)
  }

  public func list(
    episodeID: Int,
    baseURL: URL,
    activeTypes: [EpisodeTranslationType],
  ) async throws -> [EpisodeTranslation] {
    let types =
      activeTypes.isEmpty || activeTypes.contains(.other)
      ? nil
      : EpisodeTranslation.Kind.knownAPITypes
        .filter { activeTypes.contains($0.value.preference) }
        .keys.sorted()
    let client = Client.anime365(baseURL: baseURL)
    let pageSize = 100
    let fields = [
      "id", "type", "typeKind", "typeLang", "authorsSummary", "height", "qualityType", "priority", "seriesId",
    ]
    var translations: [EpisodeTranslation] = []
    var seenIDs: Set<Int> = []
    var offset = 0

    while true {
      try Task.checkCancellation()

      let response = try await client.listTranslations(
        query: .init(
          episodeId: episodeID,
          types: types,
          limit: pageSize,
          offset: offset,
          fields: fields.joined(separator: ","),
        ),
      )
      let page: [Components.Schemas.TranslationWithOptionalFields]
      switch response {
      case .ok(let payload):
        page = try payload.body.json.data
      case .undocumented(let statusCode, _):
        throw UnexpectedStatusCode(code: statusCode)
      }

      let pageTranslations = try page.map { try EpisodeTranslation($0, episodeID: episodeID) }
      translations.append(contentsOf: pageTranslations.filter { seenIDs.insert($0.id).inserted })

      guard page.count == pageSize else { break }
      offset += page.count
    }

    return translations.sorted { $0.priority > $1.priority }
  }

  @MainActor
  private func playbackShow(id: Int, baseURL: URL) async -> Show? {
    try? await ShowService().get(
      id: id,
      baseURL: baseURL,
      fields: [.titles, .posterURL, .smallPosterURL, .descriptions, .genres, .year],
    )
  }
}
