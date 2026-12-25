import IchimeSettings
import IchimeShow
import OrderedCollections
import SwiftUI

struct ShowDetailsMenuButton: View {
  // MARK: SwiftUI Properties

  @Environment(\.appNavigationPath) private var appNavigationPath
  @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder

  // MARK: Properties

  let showID: Int
  let title: ShowTitle

  // MARK: Content Properties

  var body: some View {
    Button {
      self.appNavigationPath.wrappedValue.append(.show(id: self.showID, title: self.title))
    } label: {
      Label(self.title.preferredTitle(using: self.preferredTitleLanguageOrder), systemImage: "info.circle")
      if let secondaryTitle = self.title.secondaryTitle(using: self.preferredTitleLanguageOrder) {
        Text(verbatim: secondaryTitle)
      }
    }
  }
}
