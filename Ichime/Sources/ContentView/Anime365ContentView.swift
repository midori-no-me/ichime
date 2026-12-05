import SwiftUI

struct Anime365ContentView: View {
  enum Tabs: String {
    case home
    case calendar
    case myLists
    case search
  }

  // MARK: SwiftUI Properties

  @AppStorage("selectedTabAnime365") private var selectedTab: Tabs = .home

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
          .navigationTitle("Anime 365")
          .navigationSubtitle("smotret-anime.app")
        }
      }

      Tab("Календарь", systemImage: "calendar", value: .calendar) {
        NavigationStack {
          Text("Календарь")
        }
      }

      Tab("Мой список", systemImage: "list.dash", value: .myLists) {
        NavigationStack {
          Text("Мой список")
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
