import Anime365Kit
import Foundation

public struct Show: Sendable {
  // MARK: Nested Types

  public struct Episode: Identifiable, Sendable, Hashable {
    public let id: Int
    public let number: Double
    public let label: String
    public let uploadedAt: Date?
    public let type: Components.Schemas.EpisodeType?
  }

  public struct Link: Sendable {
    // MARK: Properties

    public let title: String
    public let url: URL

    // MARK: Lifecycle

    init(_ link: Components.Schemas.SeriesLink) {
      let title = link.title.trimmingCharacters(in: .whitespacesAndNewlines)
      self.title =
        if !title.isEmpty {
          title
        }
        else if let host = link.url.host(percentEncoded: false), !host.isEmpty {
          host
        }
        else {
          link.url.absoluteString
        }
      self.url = link.url
    }
  }

  // MARK: Properties

  public let id: Int?
  public let title: ShowTitle
  public let descriptions: [ShowDescription]
  public let posterURL: URL?
  public let smallPosterURL: URL?
  public let kind: ShowKind?
  public let myAnimeListID: Int?
  public let myAnimeListScore: Double?
  public let airingSeason: AiringSeason?
  public let year: Int?
  public let episodesTotal: Int?
  public let isAiring: Bool?
  public let links: [Link]
  public let genres: [String]
  public let episodes: [Episode]

  // MARK: Lifecycle

  init(_ item: Components.Schemas.SeriesWithOptionalFields) {
    self.id = item.id
    if case .SeriesTitles(let titles) = item.titles {
      self.title = ShowTitle(titles)
    }
    else {
      self.title = ShowTitle(.init())
    }
    self.descriptions = item.descriptions?.map(ShowDescription.init) ?? []
    self.posterURL = item.posterUrl
    self.smallPosterURL = item.posterUrlSmall
    self.kind = item._type?.value1.map(ShowKind.init(anime365Type:))
    self.myAnimeListID = item.myAnimeListId
    self.myAnimeListScore = item.myAnimeListScore.flatMap { $0 > 0 ? $0 : nil }
    self.airingSeason = item.season.flatMap(AiringSeason.init(anime365SeasonLabel:))
    self.year = item.year.flatMap { $0 > 0 ? $0 : nil }
    self.episodesTotal = item.numberOfEpisodes.flatMap { $0 > 0 ? $0 : nil }
    self.isAiring = item.isAiring.map { $0 == ._1 }
    self.links = item.links?.map(Link.init) ?? []
    self.genres =
      item.genres?.compactMap { genre in
        let title = genre.title.trimmingCharacters(in: .whitespacesAndNewlines)
        return title.isEmpty ? nil : title
      } ?? []
    self.episodes =
      item.episodes?.map { episode in
        Episode(
          id: episode.id,
          number: episode.episodeInt,
          label: episode.episodeFull,
          uploadedAt: ApiDateDecoder.decode(episode.firstUploadedDateTime),
          type: episode.episodeType.value1,
        )
      } ?? []
  }
}
