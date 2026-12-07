import Foundation

public struct ComposedSeriesTitle: Sendable {
  // MARK: Properties

  public let fullTitle: String
  public let russian: String?
  public let romaji: String?

  // MARK: Lifecycle

  public init(_ fullTitle: String) {
    self.fullTitle = fullTitle

    let parts = fullTitle.components(separatedBy: " / ")
    if parts.count == 2 {
      self.russian = parts[0]
      self.romaji = parts[1]
    }
    else {
      self.russian = nil
      self.romaji = nil
    }
  }
}
