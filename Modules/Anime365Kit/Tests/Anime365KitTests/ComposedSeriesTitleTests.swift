import Anime365Kit
import Testing

@Test(arguments: [
  ("Чёрный клевер / Black Clover (2017)", "Чёрный клевер", "Black Clover (2017)"),
  ("Foo / Bar/Baz", "Foo", "Bar/Baz"),
  ("Foo / / Bar", "Foo", "/ Bar"),
  ("Foo  / Bar", "Foo ", "Bar"),
  ("Foo /  Bar", "Foo", " Bar"),
  (" / Bar", "", "Bar"),
  ("Foo / ", "Foo", ""),
  (" / ", "", ""),
])
func parsesRussianAndRomajiPair(fullTitle: String, russian: String, romaji: String) {
  let title = ComposedSeriesTitle(fullTitle)

  #expect(title.fullTitle == fullTitle)
  #expect(title.russian == russian)
  #expect(title.romaji == romaji)
}

@Test(arguments: [
  "Romaji Title",
  "Foo / Bar / Baz",
  "Foo/Bar",
  "Foo /Bar",
  "Foo/ Bar",
  "Foo\t/ Bar",
  "Foo /\tBar",
  "",
])
func preservesUnsplitTitle(fullTitle: String) {
  let title = ComposedSeriesTitle(fullTitle)

  #expect(title.fullTitle == fullTitle)
  #expect(title.russian == nil)
  #expect(title.romaji == nil)
}
