import Foundation

private protocol ShikimoriResponseEnum: RawRepresentable, Decodable where RawValue == String {
  static var unrecognized: Self { get }
}

extension ShikimoriResponseEnum {
  public init(from decoder: any Decoder) throws {
    self = Self(rawValue: try decoder.singleValueContainer().decode(String.self)) ?? .unrecognized
  }
}

extension ShikimoriClient {
  public struct Anime: Decodable, Sendable {
    // MARK: Nested Types

    public enum RelationKindEnum: Decodable, Hashable, Sendable {
      case adaptation
      case alternativeSetting
      case alternativeVersion
      case character
      case fullStory
      case other
      case parentStory
      case prequel
      case sequel
      case sideStory
      case spinOff
      case summary
      case unrecognized(String)

      // MARK: Lifecycle

      public init(from decoder: any Decoder) throws {
        let value = try decoder.singleValueContainer().decode(String.self)
        self =
          switch value {
          case "adaptation": .adaptation
          case "alternative_setting": .alternativeSetting
          case "alternative_version": .alternativeVersion
          case "character": .character
          case "full_story": .fullStory
          case "other": .other
          case "parent_story": .parentStory
          case "prequel": .prequel
          case "sequel": .sequel
          case "side_story": .sideStory
          case "spin_off": .spinOff
          case "summary": .summary
          default: .unrecognized(value)
          }
      }
    }

    public enum Status: String, ShikimoriResponseEnum, Sendable {
      case announced = "anons"
      case ongoing
      case released
      case unrecognized
    }

    public enum Rating: String, ShikimoriResponseEnum, Sendable {
      case none
      case g
      case pg
      case pg13 = "pg_13"
      case r
      case rPlus = "r_plus"
      case rx
      case unrecognized
    }

    public enum Origin: String, ShikimoriResponseEnum, Sendable {
      case original
      case manga
      case webManga = "web_manga"
      case fourKomaManga = "four_koma_manga"
      case novel
      case webNovel = "web_novel"
      case visualNovel = "visual_novel"
      case lightNovel = "light_novel"
      case game
      case cardGame = "card_game"
      case music
      case radio
      case book
      case pictureBook = "picture_book"
      case mixedMedia = "mixed_media"
      case other
      case unknown
      case unrecognized
    }

    public struct IncompleteDate: Decodable, Sendable {
      // MARK: Properties

      public let year: Int?
      public let month: Int?
      public let day: Int?

      // MARK: Computed Properties

      public var exactDate: Date? {
        guard let year, let month, let day else { return nil }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let components = DateComponents(year: year, month: month, day: day)
        guard components.isValidDate(in: calendar) else { return nil }
        return calendar.date(from: components)
      }
    }

    public struct Studio: Decodable, Sendable {
      public let id: String
      public let name: String
      public let imageUrl: URL?
    }

    public struct Screenshot: Decodable, Sendable {
      public let originalUrl: URL?
    }

    public struct Related: Decodable, Sendable {
      public let relationKind: RelationKindEnum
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
    public let status: Status?
    public let airedOn: IncompleteDate?
    public let studios: [Studio]?
    public let nextEpisodeAt: String?
    public let rating: Rating?
    public let duration: Int?
    public let origin: Origin?
    public let screenshots: [Screenshot]?
    public let related: [Related]?
    public let personRoles: [PersonRole]?
    public let characterRoles: [CharacterRole]?
  }
}
