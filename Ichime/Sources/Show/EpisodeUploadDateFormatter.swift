import Foundation

enum EpisodeUploadDateFormatter {
  static func string(for date: Date, relativeTo now: Date = .now, calendar: Calendar = .current) -> String {
    let elapsed = now.timeIntervalSince(date)
    let isRecent = elapsed >= 0 && elapsed < 24 * 3_600
    let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now))
    let isYesterday = yesterday.map { calendar.isDate(date, inSameDayAs: $0) } ?? false

    if isRecent || isYesterday {
      let relative = RelativeDateTimeFormatter()
      relative.calendar = calendar
      relative.locale = .autoupdatingCurrent
      relative.unitsStyle = .short
      relative.dateTimeStyle = .named
      relative.formattingContext = .beginningOfSentence

      if isRecent {
        return relative.localizedString(for: date, relativeTo: now)
      }
      return relative.localizedString(from: DateComponents(day: -1))
    }

    let dayAndMonth = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
      .day()
      .month(.abbreviated)
      .locale(.autoupdatingCurrent)
    let style = calendar.isDate(date, equalTo: now, toGranularity: .year) ? dayAndMonth : dayAndMonth.year()

    return date.formatted(style)
  }
}
