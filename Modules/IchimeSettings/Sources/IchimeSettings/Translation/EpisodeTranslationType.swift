public enum EpisodeTranslationType: String, CaseIterable, Identifiable, Sendable {
  case russianSubtitles
  case russianDub
  case englishSubtitles
  case englishDub
  case ukrainianSubtitles
  case ukrainianDub
  case original
  case japaneseSubtitles
  case otherDub

  // MARK: Computed Properties

  public var id: Self { self }

  public var title: String {
    switch self {
    case .russianSubtitles: "Русские субтитры"
    case .russianDub: "Русская озвучка"
    case .englishSubtitles: "Английские субтитры"
    case .englishDub: "Английская озвучка"
    case .ukrainianSubtitles: "Украинские субтитры"
    case .ukrainianDub: "Украинская озвучка"
    case .original: "Оригинал (raw)"
    case .japaneseSubtitles: "Японские субтитры"
    case .otherDub: "Озвучка на прочих языках"
    }
  }
}
