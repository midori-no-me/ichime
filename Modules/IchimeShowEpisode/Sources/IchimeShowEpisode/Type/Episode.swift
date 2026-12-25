import Anime365Kit
import Foundation

public struct Episode: Sendable {
  // MARK: Properties

  public let id: Int?
  public let seriesID: Int?
  public let label: String?
  public let title: String?
  public let number: Double?
  public let type: Components.Schemas.EpisodeType?
  public let uploadedAt: Date?
  public let isActive: Bool?
  public let isFirstUploaded: Bool?

  // MARK: Lifecycle

  init(_ episode: Components.Schemas.EpisodeWithOptionalFields) {
    self.id = episode.id
    self.seriesID = episode.seriesId
    self.label = Self.nonEmpty(episode.episodeFull)
    self.title = Self.nonEmpty(episode.episodeTitle)
    self.number = episode.episodeInt
    self.type = episode.episodeType
    self.uploadedAt = episode.firstUploadedDateTime.flatMap(ApiDateDecoder.decode)
    self.isActive = episode.isActive.map { $0 == ._1 }
    self.isFirstUploaded = episode.isFirstUploaded.map { $0 == ._1 }
  }

  // MARK: Static Functions

  private static func nonEmpty(_ text: String?) -> String? {
    guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
    return text
  }
}
