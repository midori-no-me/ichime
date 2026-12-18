import IchimeCore
import SwiftUI

struct WebsitePicker: View {
  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    let selection = Binding(
      get: { self.selectedWebsite },
      set: { website in
        withAnimation {
          self.selectedWebsite = website
        }
      },
    )

    Picker("Сайт", selection: selection) {
      ForEach(Website.allCases, id: \.self) { website in
        Text(website.title).tag(website)
      }
    }
  }
}
