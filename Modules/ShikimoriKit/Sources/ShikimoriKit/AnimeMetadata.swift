import Foundation

extension ShikimoriClient {
  public struct AnimeMetadata: Decodable, Sendable {
    // MARK: Nested Types

    public struct Studio: Decodable, Sendable {
      public let id: String
      public let name: String
      public let imageUrl: URL?
    }

    public struct Screenshot: Decodable, Sendable {
      public let originalUrl: URL?
    }

    public struct Related: Decodable, Sendable {
      // MARK: Nested Types

      public struct Anime: Decodable, Sendable {
        public let malId: String?
      }

      // MARK: Properties

      public let relationKind: String
      public let anime: Anime?
    }

    public struct RoleSubject: Decodable, Sendable {
      // MARK: Nested Types

      public struct Poster: Decodable, Sendable {
        public let mainAlt2xUrl: URL?
      }

      // MARK: Properties

      public let name: String
      public let poster: Poster?
    }

    public struct PersonRole: Decodable, Sendable {
      public let id: String
      public let rolesRu: [String]
      public let person: RoleSubject?
    }

    public struct CharacterRole: Decodable, Sendable {
      public let id: String
      public let rolesRu: [String]
      public let character: RoleSubject?
    }

    // MARK: Properties

    public let studios: [Studio]?
    public let nextEpisodeAt: String?
    public let rating: String?
    public let duration: Int?
    public let origin: String?
    public let screenshots: [Screenshot]?
    public let related: [Related]?
    public let personRoles: [PersonRole]?
    public let characterRoles: [CharacterRole]?
  }
}
