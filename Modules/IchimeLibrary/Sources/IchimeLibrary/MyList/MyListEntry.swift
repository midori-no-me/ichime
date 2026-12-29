import Anime365Kit
import Foundation
import IchimeShow

public struct MyListEntry: Identifiable, Sendable, Hashable {
  // MARK: Properties

  public let id: Int
  public let title: ShowTitle
  public let posterURL: URL?
  public let status: MyListStatus?
  public let episodes: Int
  public let score: Int?
  public let addedAt: Date?
  public let watchedAt: Date?
  public let updatedAt: Date?

  // MARK: Lifecycle

  init(
    id: Int,
    title: ShowTitle,
    posterURL: URL?,
    status: MyListStatus?,
    episodes: Int,
    score: Int?,
    addedAt: Date?,
    watchedAt: Date?,
    updatedAt: Date?,
  ) {
    self.id = id
    self.title = title
    self.posterURL = posterURL
    self.status = status
    self.episodes = episodes
    self.score = score
    self.addedAt = addedAt
    self.watchedAt = watchedAt
    self.updatedAt = updatedAt
  }

  init(_ response: Components.Schemas.AnimeListEntry) {
    let status: MyListStatus? =
      switch response.status.value1 {
      case .rewatching: .watching
      case .some(let status): MyListStatus(rawValue: status.rawValue)
      case nil: response.status.value2.flatMap(MyListStatus.init(rawValue:))
      }

    self.init(
      id: response.seriesId,
      title: ShowTitle(ComposedSeriesTitle(response.series.title)),
      posterURL: response.series.posterUrl,
      status: status,
      episodes: response.episodes,
      score: response.score > 0 ? response.score : nil,
      addedAt: response.startedDateTime.flatMap(ApiDateDecoder.decode),
      watchedAt: response.endedDateTime.flatMap(ApiDateDecoder.decode),
      updatedAt: response.updatedDateTime.flatMap(ApiDateDecoder.decode),
    )
  }
}
