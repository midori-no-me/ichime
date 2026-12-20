import Foundation
import IchimeUtils
import Testing

private let moscowCalendar: Calendar = {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = TimeZone(identifier: "Europe/Moscow")!
  return calendar
}()

@Test(arguments: [
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2026-12-31T09:00:00Z",
    localeIdentifier: "ru_RU",
    expectedCompact: "Вчера, 12:00",
    expectedShort: "Вчера, 12:00",
    expectedLong: "Вчера, 12:00",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2027-01-01T09:00:00Z",
    localeIdentifier: "ru_RU",
    expectedCompact: "Сегодня, 12:00",
    expectedShort: "Сегодня, 12:00",
    expectedLong: "Сегодня, 12:00",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2027-01-02T09:00:00Z",
    localeIdentifier: "ru_RU",
    expectedCompact: "Завтра, 12:00",
    expectedShort: "Завтра, 12:00",
    expectedLong: "Завтра, 12:00",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2027-01-04T09:00:00Z",
    localeIdentifier: "ru_RU",
    expectedCompact: "4 янв.",
    expectedShort: "Пн, 4 янв., 12:00",
    expectedLong: "Понедельник, 4 января в 12:00",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2028-01-04T09:00:00Z",
    localeIdentifier: "ru_RU",
    expectedCompact: "4 янв. 2028 г.",
    expectedShort: "4 янв. 2028 г., 12:00",
    expectedLong: "4 января 2028 г. в 12:00",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2026-12-31T09:00:00Z",
    localeIdentifier: "en_US",
    expectedCompact: "Yesterday at 12:00 PM",
    expectedShort: "Yesterday at 12:00 PM",
    expectedLong: "Yesterday at 12:00 PM",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2027-01-01T09:00:00Z",
    localeIdentifier: "en_US",
    expectedCompact: "Today at 12:00 PM",
    expectedShort: "Today at 12:00 PM",
    expectedLong: "Today at 12:00 PM",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2027-01-02T09:00:00Z",
    localeIdentifier: "en_US",
    expectedCompact: "Tomorrow at 12:00 PM",
    expectedShort: "Tomorrow at 12:00 PM",
    expectedLong: "Tomorrow at 12:00 PM",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2027-01-04T09:00:00Z",
    localeIdentifier: "en_US",
    expectedCompact: "Jan 4",
    expectedShort: "Mon, Jan 4 at 12:00 PM",
    expectedLong: "Monday, January 4 at 12:00 PM",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2028-01-04T09:00:00Z",
    localeIdentifier: "en_US",
    expectedCompact: "Jan 4, 2028",
    expectedShort: "Jan 4, 2028 at 12:00 PM",
    expectedLong: "January 4, 2028 at 12:00 PM",
  ),
  (
    currentDate: "2027-01-01T09:00:00Z",
    dateToFormat: "2027-01-01T09:00:00Z",
    localeIdentifier: "vi_VN",
    expectedCompact: "12:00 Hôm nay",
    expectedShort: "12:00 Hôm nay",
    expectedLong: "12:00 Hôm nay",
  ),
])
func formatsEpisodeReleaseDates(
  scenario: (
    currentDate: String,
    dateToFormat: String,
    localeIdentifier: String,
    expectedCompact: String,
    expectedShort: String,
    expectedLong: String,
  ),
) throws {
  let iso8601 = Date.ISO8601FormatStyle()
  let currentDate = try iso8601.parse(scenario.currentDate)
  let dateToFormat = try iso8601.parse(scenario.dateToFormat)
  let locale = Locale(identifier: scenario.localeIdentifier)
  let formats: [(EpisodeReleaseDateFormatter.Width, String)] = [
    (.compact, scenario.expectedCompact),
    (.short, scenario.expectedShort),
    (.long, scenario.expectedLong),
  ]

  for (width, expected) in formats {
    let format = EpisodeReleaseDateFormatter(width, relativeTo: currentDate, calendar: moscowCalendar).locale(locale)
    let formatted = dateToFormat.formatted(format).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    #expect(formatted == expected, "Width: \(width)")
  }
}
