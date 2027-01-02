import Foundation
import IchimeShow
import ShikimoriKit

public struct ShowDetails: Sendable {
  // MARK: Nested Types

  public enum Rating: String, Hashable, Sendable {
    case g
    case pg
    case pg13 = "pg_13"
    case r
    case rPlus = "r_plus"
    case rx

    // MARK: Computed Properties

    public var label: String {
      switch self {
      case .g: "G"
      case .pg: "PG"
      case .pg13: "PG-13"
      case .r: "R"
      case .rPlus: "R+"
      case .rx: "Rx"
      }
    }
  }

  /// Labels use Shikimori's Russian translations verbatim.
  /// https://github.com/shikimori/shikimori/blob/master/config/locales/ru.yml#L572-L589
  public enum Origin: String, Sendable {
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

    // MARK: Computed Properties

    public var label: String {
      switch self {
      case .original: String(localized: "Оригинал")
      case .manga: String(localized: "Манга")
      case .webManga: String(localized: "Веб-манга")
      case .fourKomaManga: String(localized: "Енкома")
      case .novel: String(localized: "Новелла")
      case .webNovel: String(localized: "Веб-новелла")
      case .visualNovel: String(localized: "Визуальная новелла")
      case .lightNovel: String(localized: "Ранобэ")
      case .game: String(localized: "Игра")
      case .cardGame: String(localized: "Карточная игра")
      case .music: String(localized: "Музыка")
      case .radio: String(localized: "Радио")
      case .book: String(localized: "Книга")
      case .pictureBook: String(localized: "Книга с картинками")
      case .mixedMedia: String(localized: "Более одного")
      case .other: String(localized: "Другое")
      case .unknown: String(localized: "Неизвестен")
      }
    }
  }

  public struct Studio: Identifiable, Sendable {
    public let id: Int
    public let name: String
    public let imageURL: URL?
  }

  public struct RelatedShowPreview: Identifiable, Hashable, Sendable {
    // MARK: Properties

    public let id: Int
    public let title: ShowTitle
    public let posterURL: URL?
    public let smallPosterURL: URL?
    public let kind: ShowKind?
    public let myAnimeListScore: Double?
    public let airingSeason: AiringSeason?

    // MARK: Lifecycle

    init?(show: Show) {
      guard let id = show.id else { return nil }

      self.id = id
      self.title = show.title
      self.posterURL = show.posterURL
      self.smallPosterURL = show.smallPosterURL
      self.kind = show.kind
      self.myAnimeListScore = show.myAnimeListScore
      self.airingSeason = show.airingSeason
    }

    // MARK: Static Functions

    public static func == (lhs: Self, rhs: Self) -> Bool {
      lhs.id == rhs.id
    }

    // MARK: Functions

    public func hash(into hasher: inout Hasher) {
      hasher.combine(self.id)
    }
  }

  public enum RelationKind: Hashable, Sendable {
    case sequel
    case prequel
    case parentStory
    case fullStory
    case spinOff
    case sideStory
    case alternativeVersion
    case alternativeSetting
    case adaptation
    case summary
    case character
    case other
    case unrecognized(String)

    // MARK: Computed Properties

    var displayPriority: Int {
      switch self {
      case .sequel: 12
      case .prequel: 11
      case .parentStory: 10
      case .fullStory: 9
      case .spinOff: 8
      case .sideStory: 7
      case .alternativeVersion: 6
      case .alternativeSetting: 5
      case .adaptation: 4
      case .summary: 3
      case .character: 2
      case .other: 1
      case .unrecognized: 0
      }
    }
  }

  public struct RelatedShowGroup: Identifiable, Sendable {
    // MARK: Properties

    public let relationKind: RelationKind
    public let myAnimeListIDs: [Int]

    // MARK: Computed Properties

    public var id: RelationKind { self.relationKind }
  }

  public struct Screenshot: Sendable {
    public let originalURL: URL
    public let previewURL: URL?
  }

  public struct Role: Identifiable, Sendable {
    public let id: Int
    public let rolesRu: [String]
    public let rolesEn: [String]
    public let name: String
    public let url: URL
    public let posterURL: URL?
    public let smallPosterURL: URL?
  }

  public struct Character: Identifiable, Sendable {
    public let id: Int
    public let rolesRu: [String]
    public let rolesEn: [String]
    public let name: String
    public let url: URL
    public let posterURL: URL?
    public let smallPosterURL: URL?
  }

  // MARK: Properties

  public let title: ShowTitle
  public let posterURL: URL?
  public let smallPosterURL: URL?
  public let descriptions: [ShowDescription]
  public let kind: ShowKind?
  public let myAnimeListScore: Double?
  public let airingSeason: AiringSeason?
  public let year: Int?
  public let episodesTotal: Int?
  public let episodesReleased: Double?
  public let isAiring: Bool
  public let links: [Show.Link]
  public let genres: [String]
  public let episodes: [Show.Episode]
  public let rating: Rating?
  public let episodeDuration: Duration?
  public let origin: Origin?
  public let premiereDate: Date?
  public let nextEpisodeAt: Date?
  public let studios: [Studio]
  public let screenshots: [Screenshot]
  public let relatedShowGroups: [RelatedShowGroup]
  public let personRoles: [Role]
  public let characterRoles: [Character]

  // MARK: Lifecycle

  init(show: Show, metadata: ShikimoriGraphQLClient.Anime?, relatedShowGroups: [RelatedShowGroup]) {
    self.title = show.title
    self.posterURL = show.posterURL
    self.smallPosterURL = show.smallPosterURL
    self.descriptions = show.descriptions
    self.kind = show.kind
    self.myAnimeListScore = show.myAnimeListScore
    self.airingSeason = show.airingSeason
    self.year = show.year
    self.episodesTotal = show.episodesTotal
    self.isAiring = show.isAiring ?? false
    self.links = show.links
    self.genres = show.genres
    self.episodes = show.episodes

    self.rating = metadata?.rating.flatMap { Rating(rawValue: $0.rawValue) }
    self.episodeDuration = metadata?.duration.flatMap { $0 > 0 ? .seconds($0 * 60) : nil }
    self.origin = metadata?.origin.flatMap { Origin(rawValue: $0.rawValue) }
    self.premiereDate = metadata?.airedOn?.exactDate
    self.nextEpisodeAt = metadata?.nextEpisodeAt.flatMap { try? Date.ISO8601FormatStyle().parse($0) }
    self.studios = (metadata?.studios ?? []).compactMap { studio in
      guard let id = Int(studio.id), id > 0 else { return nil }

      return Studio(id: id, name: studio.name, imageURL: studio.imageUrl)
    }
    self.screenshots = (metadata?.screenshots ?? []).compactMap { screenshot in
      guard let originalURL = screenshot.originalUrl else { return nil }

      return Screenshot(originalURL: originalURL, previewURL: screenshot.x332Url)
    }
    self.relatedShowGroups = relatedShowGroups
    self.personRoles = (metadata?.personRoles ?? []).compactMap { role in
      guard let id = Int(role.id), id > 0, let person = role.person else { return nil }

      return Role(
        id: id,
        rolesRu: Self.trimmedRoles(role.rolesRu),
        rolesEn: Self.trimmedRoles(role.rolesEn),
        name: person.name.trimmingCharacters(in: .whitespacesAndNewlines),
        url: person.url,
        posterURL: person.poster?.mainAlt2xUrl,
        smallPosterURL: person.poster?.mainAltUrl,
      )
    }
    self.characterRoles = (metadata?.characterRoles ?? []).compactMap { role in
      guard let id = Int(role.id), id > 0, let character = role.character else { return nil }

      return Character(
        id: id,
        rolesRu: Self.trimmedRoles(role.rolesRu),
        rolesEn: Self.trimmedRoles(role.rolesEn),
        name: character.name.trimmingCharacters(in: .whitespacesAndNewlines),
        url: character.url,
        posterURL: character.poster?.mainAlt2xUrl,
        smallPosterURL: character.poster?.mainAltUrl,
      )
    }

    let episodeNumberLimit = show.episodesTotal.map(Double.init) ?? .infinity
    self.episodesReleased = show.episodes.lazy
      .map(\.number)
      .filter { $0 > 0 && $0 <= episodeNumberLimit }
      .max()
  }

  // MARK: Static Functions

  private static func trimmedRoles(_ roles: [String]) -> [String] {
    roles.compactMap { role in
      let trimmed = role.trimmingCharacters(in: .whitespacesAndNewlines)
      return trimmed.isEmpty ? nil : trimmed
    }
  }
}
