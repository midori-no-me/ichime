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

  @AppStorage("lastSelectedTabAnime365") private var selectedTab: Tabs = .home

  // periphery:ignore - Accessed through the projected binding.
  @State private var homePath: [AppRoute] = []
  // periphery:ignore - Accessed through the projected binding.
  @State private var calendarPath: [AppRoute] = []
  // periphery:ignore - Accessed through the projected binding.
  @State private var myListsPath: [AppRoute] = []
  // periphery:ignore - Accessed through the projected binding.
  @State private var searchPath: [AppRoute] = []

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab(value: .home) {
        AppNavigationStack(path: self.$homePath) {
          Anime365HomeView()
        }
      } label: {
        Label("Anime 365", systemImage: "house")
          .tabLabelStyle()
      }

      Tab(value: .calendar) {
        AppNavigationStack(path: self.$calendarPath) {
          Text("Календарь")
        }
      } label: {
        Label("Календарь", systemImage: "calendar")
          .tabLabelStyle()
      }

      Tab(value: .myLists) {
        AppNavigationStack(path: self.$myListsPath) {
          #if os(tvOS)
            TVMyListView()
          #else
            MyListView()
          #endif
        }
      } label: {
        Label("Мой список", systemImage: "rectangle.stack")
          .tabLabelStyle()
      }

      Tab(value: .search, role: .search) {
        AppNavigationStack(path: self.$searchPath) {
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
      )
    )
  }
}
