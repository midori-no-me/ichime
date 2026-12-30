import Foundation

public struct CalendarEpisode: Hashable, Sendable {
  // MARK: Static Properties

  static let releaseGracePeriod: TimeInterval = 2 * 60 * 60

  // MARK: Properties

  public let show: ShowPreview
  public let episode: Int
  public let releaseDate: Date

  // MARK: Computed Properties

  public var visibleUntil: Date {
    self.releaseDate.addingTimeInterval(Self.releaseGracePeriod)
  }
}
