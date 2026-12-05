import SwiftUI

struct Hentai365ContentView: View {
  enum Tabs: String {
    case home
    case search
  }

  // MARK: SwiftUI Properties

  @AppStorage("selectedTabHentai365") private var selectedTab: Tabs = .home

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab("Главная", systemImage: "house", value: .home) {
        NavigationStack {
          ScrollView(.vertical) {
            Text("Главная")
          }
          .toolbar {
            ToolbarItem {
              ProfileButton(name: "Lupa Pupa", selectedWebsite: self.$selectedWebsite)
            }
          }
          .navigationTitle("Hentai 365")
          .navigationSubtitle("hentai365.org")
        }
      }

      Tab("Поиск", systemImage: "magnifyingglass", value: .search, role: .search) {
        NavigationStack {
          Text("Поиск")
        }
      }
    }
  }
}
