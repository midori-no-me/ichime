import IchimeShowDetails
import SwiftUI

struct ShowPeopleSection: View {
  // MARK: Properties

  let people: [ShowDetails.Role]

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: SectionHeader("Люди")) {
        ScrollView(.horizontal) {
          ShowCreditCardHStack(cards: self.people) { person in
            Button(action: {}) {
              PersonCard(
                imageURL: person.posterURL,
                smallImageURL: person.smallPosterURL,
                name: person.name,
                rolesRu: person.rolesRu,
                rolesEn: person.rolesEn,
              )
            }
            #if os(tvOS)
              .buttonStyle(.borderless)
              .buttonBorderShape(.circle)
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
