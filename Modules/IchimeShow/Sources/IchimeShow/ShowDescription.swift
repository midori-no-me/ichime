import Anime365Kit
import Foundation

public struct ShowDescription: Sendable {
  // MARK: Static Properties

  private static let lineBreakPattern = #"\h*(?:\R\h*)+"#

  // MARK: Properties

  public let source: String

  private let value: String

  // MARK: Computed Properties

  public var continuousText: String {
    self.value.replacingOccurrences(of: Self.lineBreakPattern, with: " ", options: .regularExpression)
  }

  public var paragraphText: String {
    self.value.replacingOccurrences(of: Self.lineBreakPattern, with: "\n\n", options: .regularExpression)
  }

  // MARK: Lifecycle

  init(_ description: Components.Schemas.SeriesDescription) {
    self.source = description.source.trimmingCharacters(in: .whitespacesAndNewlines)
    self.value = description.value.trimmingCharacters(in: .whitespacesAndNewlines)
  }
}
