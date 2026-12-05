import SwiftUI

struct WebsitePicker: View {
  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    Picker("Сайт", selection: self.$selectedWebsite) {
      ForEach(Website.allCases, id: \.self) { website in
        Text(website.title).tag(website)
      }
    }
  }
}
