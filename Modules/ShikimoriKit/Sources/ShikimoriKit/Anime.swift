import Foundation

extension ShikimoriClient {
  public struct Anime: Decodable, Sendable {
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
      public let relationKind: String
      public let anime: Anime?
    }

    public struct Poster: Decodable, Sendable {
      public let mainAlt2xUrl: URL?
    }

    public struct Person: Decodable, Sendable {
      public let name: String
      public let poster: Poster?
    }

    public struct Character: Decodable, Sendable {
      public let name: String
      public let poster: Poster?
    }

    public struct PersonRole: Decodable, Sendable {
      public let id: String
      public let rolesRu: [String]
      public let rolesEn: [String]
      public let person: Person?
    }

    public struct CharacterRole: Decodable, Sendable {
      public let id: String
      public let rolesRu: [String]
      public let rolesEn: [String]
      public let character: Character?
    }

    // MARK: Properties

    public let id: String?
    public let malId: String?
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
