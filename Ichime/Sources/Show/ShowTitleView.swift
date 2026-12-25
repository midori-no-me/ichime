import Foundation
import IchimeSettings
import IchimeShow
import OrderedCollections
import SwiftUI

struct ShowTitleView: View {
  // MARK: SwiftUI Properties

  @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder

  // MARK: Properties

  let title: ShowTitle

  // MARK: Content Properties

  var body: some View {
    let displayTitle = self.title.preferredTitle(using: self.preferredTitleLanguageOrder)

    Text(verbatim: displayTitle.isEmpty ? " " : displayTitle)
      .accessibilityHidden(displayTitle.isEmpty)
  }
}

#Preview {
  @Previewable @State var repository = PreferredTitleLanguageRepository(
    userDefaults: UserDefaults(suiteName: "ShowTitlePreview")
  )

  NavigationStack {
    List {
      NavigationLink("Язык названий тайтлов") {
        #if os(tvOS)
          TVTitleLanguageOrderView(repository: repository, website: .anime365)
        #else
          TitleLanguageOrderView(repository: repository, website: .anime365)
        #endif
      }

      Section("Чёрный клевер / Burakku Kurōbā") {
        ShowTitleView(title: ShowTitle(.init(romaji: "Burakku Kurōbā", ru: "Чёрный клевер", en: "Black Clover")))
      }

      Section("Foo / Bar / Baz") {
        ShowTitleView(title: ShowTitle(.init("Foo / Bar / Baz")))
      }
    }
  }
  .environment(\.preferredTitleLanguageOrder, repository.order)
}
