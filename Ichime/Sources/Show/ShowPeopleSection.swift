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
            #if os(tvOS)
              PersonCard.Button(
                action: {},
                imageURL: person.posterURL,
                smallImageURL: person.smallPosterURL,
                name: person.name,
                rolesRu: person.rolesRu,
                rolesEn: person.rolesEn,
              )
            #else
              PersonCard.Link(
                destination: person.url,
                imageURL: person.posterURL,
                smallImageURL: person.smallPosterURL,
                name: person.name,
                rolesRu: person.rolesRu,
                rolesEn: person.rolesEn,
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
