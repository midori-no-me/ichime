import Foundation

public enum PreferredTitleLanguage: String, CaseIterable, Identifiable, Sendable {
  case romaji
  case russian
  case english

  // MARK: Computed Properties

  public var id: Self { self }

  public var title: String {
    switch self {
    case .romaji: "Японский (ромадзи)"
    case .russian: "Русский"
    case .english: "Английский"
    }
  }
}
