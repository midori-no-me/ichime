import Foundation
import IchimeUtils
import Testing

@Test(arguments: [
  (
    currentDate: "2027-02-10T12:00:00Z",
    dateToFormat: "2027-02-11T00:00:00Z",
    localeIdentifier: "ru_RU",
    abbreviated: "11 февр. 2027 г.",
    long: "11 февраля 2027 г.",
  ),
  (
    currentDate: "2027-02-10T12:00:00Z",
    dateToFormat: "2027-02-11T00:00:00Z",
    localeIdentifier: "en_US",
    abbreviated: "Feb 11, 2027",
    long: "February 11, 2027",
  ),
  (
    currentDate: "2027-02-12T12:00:00Z",
    dateToFormat: "2027-02-11T23:59:59Z",
    localeIdentifier: "ru_RU",
    abbreviated: "11 февр. 2027 г.",
    long: "11 февраля 2027 г.",
  ),
  (
    currentDate: "2027-02-12T12:00:00Z",
    dateToFormat: "2027-02-11T23:59:59Z",
    localeIdentifier: "en_US",
    abbreviated: "Feb 11, 2027",
    long: "February 11, 2027",
  ),
])
func formatsPremiereDateInBothStyles(
  scenario: (currentDate: String, dateToFormat: String, localeIdentifier: String, abbreviated: String, long: String),
) throws {
  let iso8601 = Date.ISO8601FormatStyle()
  let currentDate = try iso8601.parse(scenario.currentDate)
  let dateToFormat = try iso8601.parse(scenario.dateToFormat)
  let locale = Locale(identifier: scenario.localeIdentifier)
  let abbreviatedStyle = PremiereDateFormatter.style(.abbreviated).locale(locale)
  let longStyle = PremiereDateFormatter.style(.long).locale(locale)

  #expect(abbreviatedStyle.timeZone.secondsFromGMT(for: currentDate) == 0)
  #expect(longStyle.timeZone.secondsFromGMT(for: currentDate) == 0)

  let abbreviatedDate = dateToFormat.formatted(abbreviatedStyle).split(whereSeparator: \.isWhitespace).joined(
    separator: " "
  )
  let longDate = dateToFormat.formatted(longStyle).split(whereSeparator: \.isWhitespace).joined(separator: " ")
  #expect(abbreviatedDate == scenario.abbreviated)
  #expect(longDate == scenario.long)
}
