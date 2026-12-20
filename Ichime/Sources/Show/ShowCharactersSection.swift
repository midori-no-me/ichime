import IchimeShowDetails
import SwiftUI

struct ShowCharactersSection: View {
  // MARK: SwiftUI Properties

  @Environment(\.locale) private var locale

  // MARK: Properties

  let characters: [ShowDetails.Character]

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: SectionHeader("Персонажи")) {
        ScrollView(.horizontal) {
          CharacterCardHStack(cards: self.characters) { character in
            Button(action: {}) {
              CharacterCard(
                imageURL: character.posterURL,
                name: character.name,
                roles: self.localizedRoles(for: character),
              )
            }
            #if os(tvOS)
              .buttonStyle(.borderless)
            #else
              .buttonStyle(.plain)
            #endif
          }
        }
        .scrollIndicators(.hidden)
        #if os(tvOS)
          .scrollClipDisabled()
        #endif
      }
    }
  }

  // MARK: Functions

  private func localizedRoles(for character: ShowDetails.Character) -> [String] {
    if self.locale.language.languageCode?.identifier == "ru" {
      return character.rolesRu.isEmpty ? character.rolesEn : character.rolesRu
    }
    return character.rolesEn.isEmpty ? character.rolesRu : character.rolesEn
  }
}
