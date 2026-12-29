import Foundation
import IchimeUtils
import Testing

@Test(arguments: [
  ("2027-01-05T22:30:00Z", "2027-01-05T21:30:00Z", "ru_RU", "сегодня"),
  ("2027-01-05T22:30:00Z", "2027-01-05T20:59:59Z", "ru_RU", "вчера"),
  ("2027-01-05T22:30:00Z", "2027-01-04T10:00:00Z", "ru_RU", "4 января"),
  ("2027-01-05T22:30:00Z", "2026-12-31T10:00:00Z", "ru_RU", "31 декабря 2026 г."),
  ("2026-12-31T21:00:00Z", "2026-12-31T20:59:59Z", "ru_RU", "вчера"),
  ("2027-01-05T22:30:00Z", "2027-01-07T10:00:00Z", "ru_RU", "7 января"),
  ("2027-01-05T22:30:00Z", "2027-01-05T21:30:00Z", "en_US", "today"),
  ("2027-01-05T22:30:00Z", "2027-01-05T20:59:59Z", "en_US", "yesterday"),
  ("2027-01-05T22:30:00Z", "2027-01-04T10:00:00Z", "en_US", "January 4"),
  ("2027-01-05T22:30:00Z", "2026-12-31T10:00:00Z", "en_US", "December 31, 2026"),
])
func formatsMyListDate(
  currentDate: String,
  dateToFormat: String,
  localeIdentifier: String,
  expected: String,
) throws {
  let iso8601 = Date.ISO8601FormatStyle()
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = try #require(TimeZone(identifier: "Europe/Moscow"))

  let formatter = MyListDateFormatter(relativeTo: try iso8601.parse(currentDate), calendar: calendar)
    .locale(Locale(identifier: localeIdentifier))
  let date = try iso8601.parse(dateToFormat)
  let formatted = date.formatted(formatter).split(whereSeparator: \.isWhitespace).joined(separator: " ")

  #expect(formatted == expected)
}
