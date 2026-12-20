import Foundation

public struct EpisodeReleaseDateFormatter: FormatStyle {
  // MARK: Nested Types

  public enum Width: String, Codable, Sendable {
    case compact
    case short
    case long
  }

  // MARK: Properties

  private let width: Width
  private let currentDate: Date
  private let calendar: Calendar
  private var formattingLocale: Locale = .autoupdatingCurrent

  // MARK: Lifecycle

  public init(_ width: Width, relativeTo currentDate: Date, calendar: Calendar = .autoupdatingCurrent) {
    self.width = width
    self.currentDate = currentDate
    self.calendar = calendar
  }

  // MARK: Functions

  public func locale(_ locale: Locale) -> Self {
    var style = self
    style.formattingLocale = locale
    return style
  }

  public func format(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = self.formattingLocale
    formatter.calendar = self.calendar
    formatter.timeZone = self.calendar.timeZone
    formatter.formattingContext = .beginningOfSentence

    let dayOffset = self.calendar.dateComponents(
      [.day],
      from: self.calendar.startOfDay(for: self.currentDate),
      to: self.calendar.startOfDay(for: date),
    ).day

    guard let dayOffset, (-1...1).contains(dayOffset) else {
      let isSameYear = self.calendar.isDate(date, equalTo: self.currentDate, toGranularity: .year)
      let template =
        switch self.width {
        case .compact: isSameYear ? "MMMd" : "yMMMd"
        case .short: isSameYear ? "EEEMMMdjmm" : "yMMMdjmm"
        case .long: isSameYear ? "EEEEMMMMdjmm" : "yMMMMdjmm"
        }
      formatter.setLocalizedDateFormatFromTemplate(template)
      return formatter.string(from: date)
    }

    // Keep the locale's ordering and separator for the date and time.
    formatter.dateStyle = .medium
    let absoluteDay = formatter.string(from: date)
    formatter.timeStyle = .short
    let dateAndTime = formatter.string(from: date)
    guard let dayRange = dateAndTime.range(of: absoluteDay, options: .caseInsensitive) else { return dateAndTime }

    let relativeFormatter = RelativeDateTimeFormatter()
    relativeFormatter.locale = self.formattingLocale
    relativeFormatter.calendar = self.calendar
    relativeFormatter.formattingContext =
      dayRange.lowerBound == dateAndTime.startIndex
      ? .beginningOfSentence : .middleOfSentence
    relativeFormatter.dateTimeStyle = .named
    let relativeDay = relativeFormatter.localizedString(from: DateComponents(day: dayOffset))
    return dateAndTime.replacingCharacters(in: dayRange, with: relativeDay)
  }
}
