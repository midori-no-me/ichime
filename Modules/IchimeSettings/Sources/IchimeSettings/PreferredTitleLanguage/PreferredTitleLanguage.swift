public enum PreferredTitleLanguage: String, CaseIterable, Identifiable, Sendable {
  case romaji
  case russian
  case english
  case japanese

  // MARK: Computed Properties

  public var id: Self { self }

  public var title: String {
    switch self {
    case .romaji: "Японский (ромадзи)"
    case .russian: "Русский"
    case .english: "Английский"
    case .japanese: "Японский"
    }
  }

  public var titleQualifier: String {
    switch self {
    case .romaji: "ромадзи"
    case .russian: "на русском"
    case .english: "на английском"
    case .japanese: "на японском"
    }
  }
}
