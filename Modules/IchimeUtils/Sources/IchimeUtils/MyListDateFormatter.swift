import Foundation

public struct MyListDateFormatter: FormatStyle {
  // MARK: Properties

  private let currentDate: Date
  private let calendar: Calendar
  private var formattingLocale: Locale = .autoupdatingCurrent

  // MARK: Lifecycle

  public init(relativeTo currentDate: Date = .now, calendar: Calendar = .autoupdatingCurrent) {
    self.currentDate = currentDate
    self.calendar = calendar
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

    if dayOffset.day == 0 || dayOffset.day == -1 {
      let formatter = RelativeDateTimeFormatter()
      formatter.locale = self.formattingLocale
      formatter.calendar = self.calendar
      formatter.formattingContext = .middleOfSentence
      formatter.dateTimeStyle = .named
      return formatter.localizedString(from: dayOffset)
    }

    let style = Date.FormatStyle(
      locale: self.formattingLocale,
      calendar: self.calendar,
      timeZone: self.calendar.timeZone,
    )
    .day()
    .month(.wide)

    let isSameYear = self.calendar.isDate(date, equalTo: self.currentDate, toGranularity: .year)
    return (isSameYear ? style : style.year()).format(date)
  }
}
