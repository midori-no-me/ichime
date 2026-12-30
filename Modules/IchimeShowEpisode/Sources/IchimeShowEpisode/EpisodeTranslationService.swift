import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeSettings
import IchimeShow
import IchimeUtils

public struct EpisodeTranslationService: Sendable {
  // MARK: Nested Types

  public enum Field: String, Sendable {
    case id
    case kind = "type"
    case typeKind
    case typeLang
    case authorsSummary
    case height
    case qualityType
    case priority
    case seriesID = "seriesId"
    case episode
    case series
  }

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

  // MARK: Static Functions

  private static func requestedFields(_ fields: Set<Field>?) -> String? {
    guard let fields, !fields.isEmpty else { return nil }

    return fields.map(\.rawValue).sorted().joined(separator: ",")
  }

  // MARK: Functions

  @MainActor
  public func markWatched(translationID: Int, baseURL: URL) async throws {
    guard let accessToken = self.authSession.accessToken else { throw MarkWatchedError.authenticationRequired }

    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
    switch try await client.markTranslationWatched(
      path: .init(id: translationID),
      query: .init(accessToken: accessToken),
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

    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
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
    let types = EpisodeTranslation.Kind.apiTypes(for: activeTypes)
    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
    let pageSize = 100
    let fields: Set<Field> = [
      .id, .kind, .typeKind, .typeLang, .authorsSummary, .height, .qualityType, .priority, .seriesID,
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
          fields: Self.requestedFields(fields),
        )
      )
      let page: [Components.Schemas.TranslationWithOptionalFields]
      switch response {
      case .ok(let payload):
        page = try payload.body.json.data
      case .undocumented(let statusCode, _):
        throw UnexpectedStatusCode(code: statusCode)
      }

      let pageTranslations = try page.map { try EpisodeTranslation(Translation($0), episodeID: episodeID) }
      translations.append(contentsOf: pageTranslations.filter { seenIDs.insert($0.id).inserted })

      guard page.count == pageSize else { break }

      offset += page.count
    }

    return translations.sorted { $0.priority > $1.priority }
  }

  public func loadRecentVideos(
    baseURL: URL,
    offset: Int,
    activeTypes: [EpisodeTranslationType],
  ) async throws -> (videos: [RecentEpisodeVideo], nextOffset: Int?) {
    let page = try await self.loadRecent(
      baseURL: baseURL,
      offset: offset,
      activeTypes: activeTypes,
      fields: [
        .id, .kind, .typeKind, .typeLang, .authorsSummary, .height, .qualityType, .priority, .seriesID, .episode,
        .series,
      ],
    )
    return (page.translations.compactMap(RecentEpisodeVideo.init), page.nextOffset)
  }

  /// Omitting `fields` uses the server's default field selection.
  public func loadRecent(
    baseURL: URL,
    offset: Int,
    activeTypes: [EpisodeTranslationType],
    fields: Set<Field>? = nil,
  ) async throws -> (translations: [Translation], nextOffset: Int?) {
    guard !activeTypes.isEmpty else { return ([], nil) }

    let types = EpisodeTranslation.Kind.apiTypes(for: activeTypes)
    let pageSize = 24
    let client = Client.anime365(baseURL: baseURL, userAgent: AppInfo.userAgent)
    let response = try await client.listTranslations(
      query: .init(
        feed: .recent,
        isActive: ._1,
        types: types,
        limit: pageSize,
        offset: offset,
        fields: Self.requestedFields(fields),
      )
    )

    switch response {
    case .ok(let payload):
      let page = try payload.body.json.data
      return (
        translations: page.map(Translation.init),
        nextOffset: page.count == pageSize ? offset + page.count : nil,
      )
    case .undocumented(let statusCode, _):
      throw UnexpectedStatusCode(code: statusCode)
    }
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
