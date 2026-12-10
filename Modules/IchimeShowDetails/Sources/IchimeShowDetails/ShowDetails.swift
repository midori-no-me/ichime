import Foundation
import IchimeShow

public struct ShowDetails: Sendable {
  public let title: ShowTitle
  public let posterURL: URL?
  public let descriptions: [Show.Description]

  private struct MissingTitle: LocalizedError {
    var errorDescription: String? { String(localized: "В ответе сайта отсутствует название тайтла.") }
  }

  init(show: Show) throws {
    guard let title = show.title else { throw MissingTitle() }
    self.title = title
    self.posterURL = show.posterURL
    self.descriptions = show.descriptions
  }
}
