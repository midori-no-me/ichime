import Foundation
import IchimeUtils
import Testing

private let moscowCalendar: Calendar = {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = TimeZone(identifier: "Europe/Moscow")!
  return calendar
}()

@Test(arguments: [
  ("ru_RU", ["Вчера, 12:00", "Сегодня, 12:00", "Завтра, 12:00"]),
  ("en_US", ["Yesterday at 12:00 PM", "Today at 12:00 PM", "Tomorrow at 12:00 PM"]),
])
func formatsNearbyEpisodeReleaseDates(localeIdentifier: String, expected: [String]) throws {
  let today = try #require(moscowCalendar.date(bySettingHour: 12, minute: 0, second: 0, of: .now))
  let dates = try [-1, 0, 1].map { offset in
    try #require(moscowCalendar.date(byAdding: .day, value: offset, to: today))
  }

  let formatted = dates.map { date in
    EpisodeReleaseDateFormatter.string(
      for: date,
      calendar: moscowCalendar,
      locale: Locale(identifier: localeIdentifier),
    )
    .split(whereSeparator: \.isWhitespace)
    .joined(separator: " ")
  }

  #expect(formatted == expected)
}

@Test(arguments: ["ru_RU", "en_US"])
func formatsAbsoluteEpisodeReleaseDates(localeIdentifier: String) throws {
  let now = Date.now
  let year = moscowCalendar.component(.year, from: now)
  let month = moscowCalendar.component(.month, from: now) <= 6 ? 9 : 3
  let sameYear = try #require(moscowCalendar.date(from: DateComponents(year: year, month: month, day: 16, hour: 12)))
  let differentYear = try #require(moscowCalendar.date(byAdding: .year, value: 1, to: sameYear))
  let locale = Locale(identifier: localeIdentifier)
  let style = Date.FormatStyle(
    locale: locale,
    calendar: moscowCalendar,
    timeZone: moscowCalendar.timeZone,
    capitalizationContext: .beginningOfSentence,
  )
  .day()
  .month(.abbreviated)
  .hour()
  .minute()

  #expect(
    EpisodeReleaseDateFormatter.string(for: sameYear, calendar: moscowCalendar, locale: locale)
      == sameYear.formatted(style.weekday(.wide))
  )
  #expect(
    EpisodeReleaseDateFormatter.string(for: differentYear, calendar: moscowCalendar, locale: locale)
      == differentYear.formatted(style.year())
  )
}
