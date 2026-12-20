import Foundation
import IchimeUtils
import Testing

@Test(arguments: [
  (
    currentDate: "2027-02-10T12:00:00Z",
    dateToFormat: "2027-02-11T00:00:00Z",
    localeIdentifier: "ru_RU",
    expectedShort: "11 февр. 2027 г.",
    expectedLong: "11 февраля 2027 г.",
  ),
  (
    currentDate: "2027-02-10T12:00:00Z",
    dateToFormat: "2027-02-11T00:00:00Z",
    localeIdentifier: "en_US",
    expectedShort: "Feb 11, 2027",
    expectedLong: "February 11, 2027",
  ),
  (
    currentDate: "2027-02-12T12:00:00Z",
    dateToFormat: "2027-02-11T23:59:59Z",
    localeIdentifier: "ru_RU",
    expectedShort: "11 февр. 2027 г.",
    expectedLong: "11 февраля 2027 г.",
  ),
  (
    currentDate: "2027-02-12T12:00:00Z",
    dateToFormat: "2027-02-11T23:59:59Z",
    localeIdentifier: "en_US",
    expectedShort: "Feb 11, 2027",
    expectedLong: "February 11, 2027",
  ),
])
func formatsPremiereDateInBothStyles(
  scenario: (
    currentDate: String,
    dateToFormat: String,
    localeIdentifier: String,
    expectedShort: String,
    expectedLong: String,
  ),
) throws {
  let dateToFormat = try Date.ISO8601FormatStyle().parse(scenario.dateToFormat)
  let locale = Locale(identifier: scenario.localeIdentifier)
  let formats: [(PremiereDateFormatter.Width, String)] = [
    (.short, scenario.expectedShort),
    (.long, scenario.expectedLong),
  ]

  for (width, expected) in formats {
    let format = PremiereDateFormatter(width).locale(locale)
    let formatted = dateToFormat.formatted(format).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    #expect(formatted == expected, "Width: \(width), current date: \(scenario.currentDate)")
  }
}
