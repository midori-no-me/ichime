import Foundation

enum PreferredTitleLanguage: String, CaseIterable, Identifiable {
  case romaji
  case russian
  case english

  var id: Self { self }

  var title: String {
    switch self {
    case .romaji: "Японский (ромадзи)"
    case .russian: "Русский"
    case .english: "Английский"
    }
  }
}
