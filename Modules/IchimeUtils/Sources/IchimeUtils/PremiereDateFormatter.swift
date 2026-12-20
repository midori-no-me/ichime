import Foundation

public struct PremiereDateFormatter: FormatStyle {
  // MARK: Nested Types

  public enum Width: Sendable {
    case short
    case long
  }

  // MARK: Properties

  private var style: Date.FormatStyle

  // MARK: Lifecycle

  public init(_ width: Width) {
    self.style = Date.FormatStyle(
      date: width == .short ? .abbreviated : .long,
      time: .omitted,
      timeZone: TimeZone(secondsFromGMT: 0)!,
    )
  }

  // MARK: Functions

  public func locale(_ locale: Locale) -> Self {
    var formatter = self
    formatter.style = self.style.locale(locale)
    return formatter
  }

  public func format(_ date: Date) -> String {
    self.style.format(date)
  }
}
