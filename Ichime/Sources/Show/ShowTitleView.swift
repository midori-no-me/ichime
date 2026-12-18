import Foundation
import IchimeSettings
import IchimeShow
import SwiftUI

struct ShowTitleView: View {
  // MARK: SwiftUI Properties

  @Environment(\.preferredTitleLanguage) private var preferredTitleLanguage

  // MARK: Properties

  let title: ShowTitle

  // MARK: Content Properties

  var body: some View {
    let displayTitle = self.title.preferredTitle(using: self.preferredTitleLanguage)

    Text(verbatim: displayTitle.isEmpty ? " " : displayTitle)
      .accessibilityHidden(displayTitle.isEmpty)
  }
}

#Preview {
  @Previewable @State var repository = PreferredTitleLanguageRepository()

  NavigationStack {
    List {
      PreferredTitleLanguagePicker(preferredTitleLanguageRepository: repository)
        .pickerStyle(.inline)

      Section("Чёрный клевер / Burakku Kurōbā") {
        ShowTitleView(title: ShowTitle(.init(romaji: "Burakku Kurōbā", ru: "Чёрный клевер", en: "Black Clover")))
      }

      Section("Foo / Bar / Baz") {
        ShowTitleView(title: ShowTitle(.init("Foo / Bar / Baz")))
      }
    }
  }
  .environment(\.preferredTitleLanguage, repository.get())
}
