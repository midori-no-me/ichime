import IchimeShowDetails
import SwiftUI

struct ShowCharactersSection: View {
  // MARK: Properties

  let characters: [ShowDetails.Character]

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: SectionHeader("Персонажи")) {
        ScrollView(.horizontal) {
          ShowCreditCardHStack(cards: self.characters) { character in
            Button(action: {}) {
              CharacterCard(
                imageURL: character.posterURL,
                smallImageURL: character.smallPosterURL,
                name: character.name,
                rolesRu: character.rolesRu,
                rolesEn: character.rolesEn,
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
    #if os(tvOS)
      .focusSection()
    #endif
  }
}
