import SwiftUI

struct ProfileButton: View {
  let name: String
  @Binding var selectedWebsite: Website

  var body: some View {
    Menu {
      Button(action: {}) {
        Text(verbatim: self.name)
      }

      Picker("Сайт", selection: self.$selectedWebsite) {
        ForEach(Website.allCases, id: \.self) { website in
          Text(website.title).tag(website)
        }
      }
      .pickerStyle(.inline)

      Button("Настройки") {
      }
    } label: {
      InitialsLabel(name: self.name)
    }
    .accessibilityLabel(Text(verbatim: self.name))
  }
}

#Preview {
  @Previewable @State var selectedWebsite: Website = .anime365

  NavigationStack {
    Color.clear
      .toolbar {
        ToolbarItem {
          ProfileButton(name: "W", selectedWebsite: $selectedWebsite)
        }
        ToolbarItem {
          ProfileButton(name: "W W", selectedWebsite: $selectedWebsite)
        }
        ToolbarItem {
          ProfileButton(name: "🌻 🐈", selectedWebsite: $selectedWebsite)
        }
      }
  }
}
