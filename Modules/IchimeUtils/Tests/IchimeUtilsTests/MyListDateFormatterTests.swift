import Foundation
import IchimeUtils
import Testing

@Test(
  arguments: [
    ("2027-01-05T22:30:00Z", "2027-01-05T21:30:00Z", "ru_RU", "сегодня", "сегодня"),
    ("2027-01-05T22:30:00Z", "2027-01-05T20:59:59Z", "ru_RU", "вчера", "вчера"),
    ("2027-01-05T22:30:00Z", "2027-01-04T10:00:00Z", "ru_RU", "4 января", "04.01"),
    ("2027-01-05T22:30:00Z", "2026-12-31T10:00:00Z", "ru_RU", "31 декабря 2026 г.", "31.12.2026"),
    ("2026-12-31T21:00:00Z", "2026-12-31T20:59:59Z", "ru_RU", "вчера", "вчера"),
    ("2027-01-05T22:30:00Z", "2027-01-07T10:00:00Z", "ru_RU", "завтра", "завтра"),
    ("2027-01-05T22:30:00Z", "2028-01-04T10:00:00Z", "ru_RU", "4 января 2028 г.", "04.01.2028"),
    ("2027-01-05T22:30:00Z", "2027-01-05T21:30:00Z", "en_US", "today", "today"),
    ("2027-01-05T22:30:00Z", "2027-01-05T20:59:59Z", "en_US", "yesterday", "yesterday"),
    ("2027-01-05T22:30:00Z", "2027-01-04T10:00:00Z", "en_US", "January 4", "1/4"),
    ("2027-01-05T22:30:00Z", "2026-12-31T10:00:00Z", "en_US", "December 31, 2026", "12/31/2026"),
    ("2026-12-31T21:00:00Z", "2026-12-31T20:59:59Z", "en_US", "yesterday", "yesterday"),
    ("2027-01-05T22:30:00Z", "2027-01-07T10:00:00Z", "en_US", "tomorrow", "tomorrow"),
    ("2027-01-05T22:30:00Z", "2028-01-04T10:00:00Z", "en_US", "January 4, 2028", "1/4/2028"),
  ],
  [MyListDateFormatter.Style.full, .compact],
)
func formatsMyListDate(
  scenario: (
    currentDate: String,
    dateToFormat: String,
    localeIdentifier: String,
    expectedFull: String,
    expectedCompact: String,
  ),
  style: MyListDateFormatter.Style,
) throws {
  let iso8601 = Date.ISO8601FormatStyle()
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = try #require(TimeZone(identifier: "Europe/Moscow"))

  let formatter = MyListDateFormatter(
    relativeTo: try iso8601.parse(scenario.currentDate),
    calendar: calendar,
    style: style,
  )
  .locale(Locale(identifier: scenario.localeIdentifier))
  let date = try iso8601.parse(scenario.dateToFormat)
  let formatted = date.formatted(formatter).split(whereSeparator: \.isWhitespace).joined(separator: " ")
  let expected = style == .full ? scenario.expectedFull : scenario.expectedCompact

  #expect(formatted == expected)
}
