import Foundation

public struct MyListDateFormatter: FormatStyle {
  // MARK: Nested Types

  public enum Style: Codable, Hashable, Sendable {
    case full
    case compact
  }

  // MARK: Properties

  private let currentDate: Date
  private let calendar: Calendar
  private let style: Style
  private var formattingLocale: Locale = .autoupdatingCurrent

  // MARK: Lifecycle

  public init(
    relativeTo currentDate: Date = .now,
    calendar: Calendar = .autoupdatingCurrent,
    style: Style = .full,
  ) {
    self.currentDate = currentDate
    self.calendar = calendar
    self.style = style
  }

  // MARK: Functions

  public func locale(_ locale: Locale) -> Self {
    var formatter = self
    formatter.formattingLocale = locale
    return formatter
  }

  public func format(_ date: Date) -> String {
    let dayOffset = self.calendar.dateComponents(
      [.day],
      from: self.calendar.startOfDay(for: self.currentDate),
      to: self.calendar.startOfDay(for: date),
    )

    if let days = dayOffset.day, (-1...1).contains(days) {
      let formatter = RelativeDateTimeFormatter()
      formatter.locale = self.formattingLocale
      formatter.calendar = self.calendar
      formatter.formattingContext = .middleOfSentence
      formatter.dateTimeStyle = .named
      return formatter.localizedString(from: dayOffset)
    }

    let isSameYear = self.calendar.isDate(date, equalTo: self.currentDate, toGranularity: .year)
    let format = Date.FormatStyle(
      date: self.style == .compact ? .numeric : .omitted,
      time: .omitted,
      locale: self.formattingLocale,
      calendar: self.calendar,
      timeZone: self.calendar.timeZone,
    )

    if self.style == .compact {
      return isSameYear ? self.compactDateWithoutYear(date, format: format) : format.format(date)
    }

    let fullFormat = format.day().month(.wide)
    return (isSameYear ? fullFormat : fullFormat.year()).format(date)
  }

  private func compactDateWithoutYear(_ date: Date, format: Date.FormatStyle) -> String {
    // Keep the day and month from the system's numeric format, including their order and separator.
    let formatted =
      if #available(iOS 18, macOS 15, tvOS 18, watchOS 11, visionOS 2, *) {
        format.attributedStyle.format(date)
      }
      else {
        format.attributed.format(date)
      }
    let fields = formatted.runs.filter { $0.dateField == .day || $0.dateField == .month }
    guard let first = fields.first, let last = fields.last else {
      return String(formatted.characters)
    }

    return String(formatted.characters[first.range.lowerBound..<last.range.upperBound])
  }
}
