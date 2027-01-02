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
            #if os(tvOS)
              CharacterCard.Button(
                action: {},
                imageURL: character.posterURL,
                smallImageURL: character.smallPosterURL,
                name: character.name,
                rolesRu: character.rolesRu,
                rolesEn: character.rolesEn,
              )
            #else
              CharacterCard.Link(
                destination: character.url,
                imageURL: character.posterURL,
                smallImageURL: character.smallPosterURL,
                name: character.name,
                rolesRu: character.rolesRu,
                rolesEn: character.rolesEn,
              )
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
