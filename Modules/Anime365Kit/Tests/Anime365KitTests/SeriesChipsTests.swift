import Anime365Kit
import Testing

@Test
func emptySelectionOmitsChips() throws {
  var chips = SeriesChips()
  #expect(try chips.build() == nil)

  chips.add(.type, values: [], matching: .exclude)
  #expect(try chips.build() == nil)
}

@Test
func combinesRepeatedValuesAndKeepsOperatorsSeparate() throws {
  var chips = SeriesChips()
  chips.add(.type, "tv")
  chips.add(.type, values: ["music", "pv", "cm"], matching: .exclude)
  chips.add(.genre, values: [.init(2), .init(1)], matching: .all)
  chips.add(.type, values: ["ona", "tv"])
  chips.add(.genre, .init(3), matching: .exclude)
  chips.add(.genreOperator, "and")

  #expect(try chips.build() == "type!=music,pv,cm;type=tv,ona;genre!=3;genre@=2,1;genre_op=and")
}

@Test
func encodesFlagsPresetsRangesAndCustomFields() throws {
  var chips = SeriesChips()
  chips.add(.yearSeason, .range(from: "winter_2025", through: "winter_2026"))
  chips.add(.yearSeason, "decade_1990")
  chips.add(.rating, values: [.atLeast("8.5"), .atMost("5"), "top100"])
  chips.add(.isAiring, .flag(true))
  chips.add(.isActive, .flag(false))
  chips.add(.init(rawValue: "custom_field"), "custom_value")

  let expected =
    "yearseason=winter_2025-winter_2026,decade_1990;rating=8.5-,-5,top100;"
    + "isAiring=1;isActive=0;custom_field=custom_value"
  #expect(try chips.build() == expected)
}

@Test(arguments: ["", "tv,ova", "tv;genre", "type=tv"])
func rejectsInvalidValueTokens(token: String) {
  var chips = SeriesChips()
  chips.add(.type, .token(token))

  #expect(throws: SeriesChips.BuildError.invalidValue(token)) {
    try chips.build()
  }
}

@Test
func rejectsDelimitersInRangeBounds() {
  var chips = SeriesChips()
  chips.add(.rating, .range(from: "7", through: "8;isAiring=0"))

  #expect(throws: SeriesChips.BuildError.invalidValue("8;isAiring=0")) {
    try chips.build()
  }
}

@Test(arguments: ["", "type!", "genre@", "type=tv", "year season", "type,genre", "type;genre"])
func rejectsInvalidFieldNames(field: String) {
  var chips = SeriesChips()
  chips.add(.init(rawValue: field), "value")

  #expect(throws: SeriesChips.BuildError.invalidField(field)) {
    try chips.build()
  }
}
