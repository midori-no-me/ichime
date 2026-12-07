import Foundation
import IchimeLibrary
import IchimeSettings
import SwiftUI

struct ShowTitleView: View {
  // MARK: Properties

  let title: ShowTitle
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository

  // MARK: Content Properties

  var body: some View {
    let displayTitle = self.title.preferredTitle(using: self.preferredTitleLanguageRepository)

    Text(verbatim: displayTitle.isEmpty ? " " : displayTitle)
      .accessibilityHidden(displayTitle.isEmpty)
  }
}

#Preview {
  let repository: PreferredTitleLanguageRepository = .init()

  NavigationStack {
    List {
      PreferredTitleLanguagePicker(preferredTitleLanguageRepository: repository)
        .pickerStyle(.inline)

      Section("Чёрный клевер / Burakku Kurōbā") {
        ShowTitleView(
          title: ShowTitle(
            romaji: "Burakku Kurōbā",
            english: "Black Clover",
            russian: "Чёрный клевер",
            fullTitle: "Чёрный клевер / Burakku Kurōbā",
          ),
          preferredTitleLanguageRepository: repository,
        )
      }

      Section("Foo / Bar / Baz") {
        ShowTitleView(
          title: ShowTitle(fullTitle: "Foo / Bar / Baz"),
          preferredTitleLanguageRepository: repository,
        )
      }
    }
  }
}
