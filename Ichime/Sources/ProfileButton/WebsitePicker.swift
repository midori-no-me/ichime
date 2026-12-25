import IchimeCore
import SwiftUI

struct WebsitePicker: View {
  // MARK: SwiftUI Properties

  @Environment(.websiteSelection) private var websiteSelection

  // MARK: Content Properties

  var body: some View {
    Picker("Сайт", selection: self.websiteSelection.animation()) {
      ForEach(Website.allCases, id: \.self) { website in
        Text(website.title).tag(website)
      }
    }
  }
}
