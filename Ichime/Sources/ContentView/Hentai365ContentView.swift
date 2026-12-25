import SwiftUI

struct Hentai365ContentView: View {
  // MARK: Nested Types

  enum Tabs: String {
    case home
    case search
  }

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedTabHentai365") private var selectedTab: Tabs = .home

  // periphery:ignore - Accessed through the projected binding.
  @State private var homePath: [AppRoute] = []
  // periphery:ignore - Accessed through the projected binding.
  @State private var searchPath: [AppRoute] = []

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab(value: .home) {
        AppNavigationStack(path: self.$homePath) {
          Hentai365HomeView()
        }
      } label: {
        Label("Hentai 365", systemImage: "house")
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
