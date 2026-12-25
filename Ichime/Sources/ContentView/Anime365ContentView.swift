import IchimeCore
import SwiftUI

struct Anime365ContentView: View {
  // MARK: Nested Types

  enum Tabs: String {
    case home
    case calendar
    case myLists
    case search
  }

  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  @AppStorage("lastSelectedTabAnime365") private var selectedTab: Tabs = .home

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab(value: .home) {
        Anime365HomeView(selectedWebsite: self.$selectedWebsite)
      } label: {
        Label("Anime 365", systemImage: "house")
          .tabLabelStyle()
      }

      Tab(value: .calendar) {
        NavigationStack {
          Text("Календарь")
        }
      } label: {
        Label("Календарь", systemImage: "calendar")
          .tabLabelStyle()
      }

      Tab(value: .myLists) {
        NavigationStack {
          Text("Мой список")
        }
      } label: {
        Label("Мой список", systemImage: "rectangle.stack")
          .tabLabelStyle()
      }

      Tab(value: .search, role: .search) {
        NavigationStack {
          Text("Поиск")
        }
      } label: {
        Label("Поиск", systemImage: "magnifyingglass")
          .tabLabelStyle(tvOS: .iconOnly)
      }
    }
    .modifier(
      WatchedConfirmationAlert(
        source: .startup,
        website: .anime365,
      )
    )
  }
}
