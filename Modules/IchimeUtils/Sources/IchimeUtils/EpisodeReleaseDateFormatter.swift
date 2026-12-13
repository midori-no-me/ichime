import Foundation

public enum EpisodeReleaseDateFormatter {
  public static func string(
    for date: Date,
    calendar: Calendar = .autoupdatingCurrent,
    locale: Locale = .autoupdatingCurrent,
  ) -> String {
    let now = Date.now
    let formatter = DateFormatter()
    formatter.locale = locale
    formatter.calendar = calendar
    formatter.timeZone = calendar.timeZone
    formatter.formattingContext = .beginningOfSentence

    let dayOffset = calendar.dateComponents(
      [.day],
      from: calendar.startOfDay(for: now),
      to: calendar.startOfDay(for: date),
    ).day

    if let dayOffset, (-1...1).contains(dayOffset) {
      formatter.dateStyle = .medium
      formatter.timeStyle = .short
      formatter.doesRelativeDateFormatting = true
    }
    else {
      let template = calendar.isDate(date, equalTo: now, toGranularity: .year) ? "EEEEMMMdjmm" : "yMMMdjmm"
      formatter.setLocalizedDateFormatFromTemplate(template)
    }

    return formatter.string(from: date)
  }
}
