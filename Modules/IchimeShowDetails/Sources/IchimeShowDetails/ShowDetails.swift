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

  public struct RelatedAnime: Sendable {
    public let relationKind: String
    public let myAnimeListID: Int
  }

  public struct Role: Identifiable, Sendable {
    public let id: Int
    public let rolesRu: [String]
    public let rolesEn: [String]
    public let name: String
    public let posterURL: URL?
  }

  public struct Character: Identifiable, Sendable {
    public let id: Int
    public let rolesRu: [String]
    public let rolesEn: [String]
    public let name: String
    public let posterURL: URL?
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
  public let screenshotURLs: [URL]
  public let relatedAnime: [RelatedAnime]
  public let personRoles: [Role]
  public let characterRoles: [Character]

  // MARK: Lifecycle

  init(show: Show, metadata: ShikimoriClient.Anime?) {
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

    self.rating = metadata?.rating.flatMap(Rating.init(rawValue:))
    self.episodeDuration = metadata?.duration.flatMap { $0 > 0 ? .seconds($0 * 60) : nil }
    self.origin = metadata?.origin.flatMap(Origin.init(rawValue:))
    self.premiereDate = metadata?.airedOn?.exactDate
    self.nextEpisodeAt = metadata?.nextEpisodeAt.flatMap { try? Date.ISO8601FormatStyle().parse($0) }
    self.studios = (metadata?.studios ?? []).compactMap { studio in
      guard let id = Int(studio.id), id > 0 else { return nil }
      return Studio(id: id, name: studio.name, imageURL: studio.imageUrl)
    }
    self.screenshotURLs = metadata?.screenshots?.compactMap(\.originalUrl) ?? []
    self.relatedAnime = (metadata?.related ?? []).compactMap { related in
      guard let malID = related.anime?.malId, let id = Int(malID), id > 0 else { return nil }
      return RelatedAnime(relationKind: related.relationKind, myAnimeListID: id)
    }
    self.personRoles = (metadata?.personRoles ?? []).compactMap { role in
      guard let id = Int(role.id), id > 0, let person = role.person else { return nil }
      return Role(
        id: id,
        rolesRu: Self.trimmedRoles(role.rolesRu),
        rolesEn: Self.trimmedRoles(role.rolesEn),
        name: person.name.trimmingCharacters(in: .whitespacesAndNewlines),
        posterURL: person.poster?.mainAlt2xUrl,
      )
    }
    self.characterRoles = (metadata?.characterRoles ?? []).compactMap { role in
      guard let id = Int(role.id), id > 0, let character = role.character else { return nil }
      return Character(
        id: id,
        rolesRu: Self.trimmedRoles(role.rolesRu),
        rolesEn: Self.trimmedRoles(role.rolesEn),
        name: character.name.trimmingCharacters(in: .whitespacesAndNewlines),
        posterURL: character.poster?.mainAlt2xUrl,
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
