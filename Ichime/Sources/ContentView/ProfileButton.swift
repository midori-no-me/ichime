import SwiftUI

struct ProfileButton: View {
  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository

  @Binding var selectedWebsite: Website

  let name: String

  @State private var showSettingsSheet = false

  var body: some View {
    Menu {
      Button(action: {}) {
        Text(verbatim: self.name)
      }

      WebsitePicker(selectedWebsite: self.$selectedWebsite)
        .pickerStyle(.inline)

      Button("Настройки") {
        self.showSettingsSheet = true
      }
    } label: {
      InitialsLabel(name: self.name)
    }
    .accessibilityLabel(Text(verbatim: self.name))
    .sheet(isPresented: self.$showSettingsSheet) {
      NavigationStack {
        SettingsView(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
        )
      }
    }
  }
}
