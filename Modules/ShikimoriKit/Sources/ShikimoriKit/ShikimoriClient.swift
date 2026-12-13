import Foundation

public struct ShikimoriClient: Sendable {
  // MARK: Nested Types

  private struct Query: Encodable {
    // MARK: Nested Types

    struct Variables: Encodable {
      let page: Int
      let limit: Int
      let order: String
      let rating: String
      let censored: Bool
      let season: String?
      let status: String?
    }

    // MARK: Properties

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
    let variables: Variables
  }

  private struct Response: Decodable {
    // MARK: Nested Types

    struct Payload: Decodable {
      // MARK: Nested Types

      struct Anime: Decodable {
        let id: String
      }

      // MARK: Properties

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
    self.endpoint = baseURL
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
    var request = URLRequest(url: self.endpoint)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue("Ichime", forHTTPHeaderField: "User-Agent")
    let variables = Query.Variables(
      page: page,
      limit: limit,
      order: order,
      rating: rating,
      censored: censored,
      season: season,
      status: status,
    )
    request.httpBody = try JSONEncoder().encode(Query(variables: variables))

    let (data, response) = try await self.session.data(for: request)
    guard let response = response as? HTTPURLResponse else { throw RequestError.invalidResponse }
    guard (200..<300).contains(response.statusCode) else { throw RequestError.httpStatus(response.statusCode) }

    let result = try JSONDecoder().decode(Response.self, from: data)
    if let errors = result.errors, !errors.isEmpty {
      throw RequestError.graphQL(errors.map(\.message))
    }
    guard let payload = result.data else { throw RequestError.invalidResponse }

    return try payload.animes.map { anime in
      guard let id = Int(anime.id), id > 0 else { throw RequestError.invalidResponse }
      return id
    }
  }
}
