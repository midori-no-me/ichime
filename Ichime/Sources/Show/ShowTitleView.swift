import Foundation
import IchimeSettings
import IchimeShow
import SwiftUI

struct ShowTitleView: View {
  // MARK: Properties

  let title: ShowTitle
  let preferredTitleLanguage: PreferredTitleLanguage

  // MARK: Content Properties

  var body: some View {
    let displayTitle = self.title.preferredTitle(using: self.preferredTitleLanguage)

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
          title: ShowTitle(.init(romaji: "Burakku Kurōbā", ru: "Чёрный клевер", en: "Black Clover")),
          preferredTitleLanguage: repository.get(),
        )
      }

      Section("Foo / Bar / Baz") {
        ShowTitleView(
          title: ShowTitle(.init("Foo / Bar / Baz")),
          preferredTitleLanguage: repository.get(),
        )
      }
    }
  }
}
