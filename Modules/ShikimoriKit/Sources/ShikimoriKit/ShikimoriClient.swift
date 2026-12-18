import Foundation

public struct ShikimoriClient: Sendable {
  // MARK: Nested Types

  private struct Query<Variables: Encodable>: Encodable {
    let query: String
    let variables: Variables
  }

  private struct CatalogVariables: Encodable {
    let page: Int
    let limit: Int
    let order: String
    let rating: String
    let censored: Bool
    let season: String?
    let status: String?
  }

  private struct MetadataVariables: Encodable {
    let ids: String
  }

  private struct AnimeID: Decodable {
    let id: String
  }

  private struct Response<Anime: Decodable>: Decodable {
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

  // MARK: Properties

  private let endpoint: URL
  private let session: URLSession

  // MARK: Lifecycle

  public init(baseURL: URL, session: URLSession = .shared) {
    self.endpoint =
      baseURL
      .appendingPathComponent("api", isDirectory: true)
      .appendingPathComponent("graphql", isDirectory: false)
    self.session = session
  }

  // MARK: Functions

  public func animeIDs(
    rating: String,
    censored: Bool,
    order: String,
    page: Int = 1,
    limit: Int,
    season: String? = nil,
    status: String? = nil,
  ) async throws -> [Int] {
    let query = """
      query CatalogAnimeIDs(
        $page: Int!, $limit: Int!, $order: OrderEnum!, $rating: RatingString!, $censored: Boolean!,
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
    let animes: [AnimeID] = try await self.fetchAnimes(Query(query: query, variables: variables))

    return try animes.map { anime in
      guard let id = Int(anime.id), id > 0 else { throw RequestError.invalidResponse }
      return id
    }
  }

  public func animeMetadata(myAnimeListID: Int) async throws -> AnimeMetadata? {
    let query = """
      query AnimeMetadata($ids: String!) {
        animes(ids: $ids, limit: 1, censored: false) {
          studios { id name imageUrl }
          nextEpisodeAt
          rating
          duration
          origin
          screenshots { originalUrl }
          related { relationKind anime { malId } }
          personRoles {
            id
            rolesRu
            person { name poster { mainAlt2xUrl } }
          }
          characterRoles {
            id
            rolesRu
            character { name poster { mainAlt2xUrl } }
          }
        }
      }
      """
    let variables = MetadataVariables(ids: String(myAnimeListID))
    let animes: [AnimeMetadata] = try await self.fetchAnimes(Query(query: query, variables: variables))
    return animes.first
  }

  private func fetchAnimes<Variables: Encodable, Anime: Decodable>(_ query: Query<Variables>) async throws -> [Anime] {
    var request = URLRequest(url: self.endpoint)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue("Ichime", forHTTPHeaderField: "User-Agent")
    request.httpBody = try JSONEncoder().encode(query)

    let (data, response) = try await self.session.data(for: request)
    guard let response = response as? HTTPURLResponse else { throw RequestError.invalidResponse }
    guard (200..<300).contains(response.statusCode) else { throw RequestError.httpStatus(response.statusCode) }

    let result = try JSONDecoder().decode(Response<Anime>.self, from: data)
    if let errors = result.errors, !errors.isEmpty {
      throw RequestError.graphQL(errors.map(\.message))
    }
    guard let payload = result.data else { throw RequestError.invalidResponse }

    return payload.animes
  }
}
