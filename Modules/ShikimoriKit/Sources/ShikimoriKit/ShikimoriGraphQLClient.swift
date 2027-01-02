import Foundation

public struct ShikimoriGraphQLClient: Sendable {
  // MARK: Nested Types

  public typealias AccessTokenProvider = @Sendable (_ rejectedToken: String?) async throws -> String?

  public enum OrderEnum: String, Encodable, Sendable {
    case id
    case idDescending = "id_desc"
    case ranked
    case kind
    case popularity
    case name
    case airedOn = "aired_on"
    case episodes
    case status
    case random
    case rankedRandom = "ranked_random"
    case rankedShiki = "ranked_shiki"
    case createdAt = "created_at"
    case createdAtDescending = "created_at_desc"
    case updatedAt = "updated_at"
    case updatedAtDescending = "updated_at_desc"
  }

  private enum RequestError: LocalizedError {
    case invalidResponse
    case httpStatus(Int)
    case graphQL([String])

    // MARK: Computed Properties

    var errorDescription: String? {
      switch self {
      case .invalidResponse: String(localized: "Shikimori вернул некорректный ответ.")
      case .httpStatus(let code): String(localized: "Shikimori вернул статус-код \(code).")
      case .graphQL: String(localized: "Shikimori вернул ошибку GraphQL.")
      }
    }

    var failureReason: String? {
      guard case .graphQL(let messages) = self else { return nil }

      return messages.joined(separator: "\n")
    }
  }

  private struct Query<Variables: Encodable>: Encodable {
    let query: String
    let variables: Variables
  }

  private struct CatalogVariables: Encodable {
    let page: Int
    let limit: Int
    let order: OrderEnum
    let rating: String
    let censored: Bool
    let season: String?
    let status: String?
  }

  private struct MetadataVariables: Encodable {
    let ids: String
  }

  private struct Response: Decodable {
    // MARK: Nested Types

    struct Payload: Decodable {
      let animes: [Anime]
    }

    struct GraphQLError: Decodable {
      let message: String
    }

    // MARK: Properties

    let data: Payload?
    let errors: [GraphQLError]?
  }

  // MARK: Properties

  private let endpoint: URL
  private let userAgent: String
  private let accessTokenProvider: AccessTokenProvider?
  private let session: URLSession

  // MARK: Lifecycle

  public init(
    baseURL: URL,
    userAgent: String,
    accessTokenProvider: AccessTokenProvider? = nil,
    session: URLSession = .shared,
  ) {
    self.endpoint =
      baseURL
      .appendingPathComponent("api", isDirectory: true)
      .appendingPathComponent("v3", isDirectory: true)
      .appendingPathComponent("titles", isDirectory: true)
      .appendingPathComponent("graphql", isDirectory: false)
    self.userAgent = userAgent
    self.accessTokenProvider = accessTokenProvider
    self.session = session
  }

  // MARK: Functions

  public func animeIDs(
    rating: String,
    censored: Bool,
    order: OrderEnum,
    page: Int = 1,
    limit: Int,
    season: String? = nil,
    status: String? = nil,
  ) async throws -> [Int] {
    let query = """
      query CatalogAnimeIDs(
        $page: PositiveInt!, $limit: PositiveInt!, $order: OrderEnum!, $rating: RatingString!, $censored: Boolean!,
        $season: SeasonString, $status: AnimeStatusString
      ) {
        animes(page: $page, limit: $limit, order: $order, rating: $rating, censored: $censored, season: $season, status: $status) {
          id
        }
      }
      """
    let variables = CatalogVariables(
      page: page,
      limit: limit,
      order: order,
      rating: rating,
      censored: censored,
      season: season,
      status: status,
    )
    let animes = try await self.fetchAnimes(Query(query: query, variables: variables))

    return try animes.map { anime in
      guard let value = anime.id, let id = Int(value), id > 0 else { throw RequestError.invalidResponse }

      return id
    }
  }

  public func animeMetadata(myAnimeListID: Int) async throws -> Anime? {
    let query = """
      query AnimeMetadata($ids: String!) {
        animes(ids: $ids, limit: 1, censored: false) {
          studios { id name imageUrl }
          airedOn { year month day }
          nextEpisodeAt
          rating
          duration
          origin
          screenshots { originalUrl x332Url }
          related { relationKind anime { malId } }
          personRoles {
            id
            rolesRu
            rolesEn
            person { name url poster { mainAlt2xUrl mainAltUrl } }
          }
          characterRoles {
            id
            rolesRu
            rolesEn
            character { name url poster { mainAlt2xUrl mainAltUrl } }
          }
        }
      }
      """
    let variables = MetadataVariables(ids: String(myAnimeListID))
    let animes = try await self.fetchAnimes(Query(query: query, variables: variables))
    return animes.first
  }

  private func fetchAnimes<Variables: Encodable>(_ query: Query<Variables>) async throws -> [Anime] {
    var request = URLRequest(url: self.endpoint)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue(self.userAgent, forHTTPHeaderField: "User-Agent")
    request.httpBody = try JSONEncoder().encode(query)

    guard let accessTokenProvider = self.accessTokenProvider else {
      return try await self.send(request, accessToken: nil)
    }

    let token = try await accessTokenProvider(nil)
    do {
      return try await self.send(request, accessToken: token)
    }
    catch RequestError.httpStatus(401) where token != nil {
      try Task.checkCancellation()
      let refreshedToken = try await accessTokenProvider(token)
      return try await self.send(request, accessToken: refreshedToken)
    }
  }

  private func send(_ request: URLRequest, accessToken: String?) async throws -> [Anime] {
    try Task.checkCancellation()
    var request = request
    if let accessToken {
      request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
    }

    let delegate = accessToken.map { _ in ShikimoriNoRedirects() }
    let (data, response) = try await self.session.data(for: request, delegate: delegate)
    guard let response = response as? HTTPURLResponse else { throw RequestError.invalidResponse }
    guard (200..<300).contains(response.statusCode) else { throw RequestError.httpStatus(response.statusCode) }

    let result = try JSONDecoder().decode(Response.self, from: data)
    if let errors = result.errors, !errors.isEmpty {
      throw RequestError.graphQL(errors.map(\.message))
    }
    guard let payload = result.data else { throw RequestError.invalidResponse }

    return payload.animes
  }
}
