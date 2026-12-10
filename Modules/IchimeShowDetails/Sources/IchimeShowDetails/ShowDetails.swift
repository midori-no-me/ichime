import Foundation
import IchimeShow

public struct ShowDetails: Sendable {
  public let title: ShowTitle
  public let posterURL: URL?
  public let description: String?

  init(show: Show) {
    self.title = ShowTitle(
      romaji: show.titles?.romaji,
      english: show.titles?.english,
      russian: show.titles?.russian,
      fullTitle: show.fullTitle ?? "",
    )
    self.posterURL = show.posterURL
    self.description = show.descriptions?.first { !$0.isEmpty }
  }
}
