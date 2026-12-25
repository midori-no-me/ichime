import IchimeCore
import SwiftUI

struct Hentai365ContentView: View {
  // MARK: Nested Types

  enum Tabs: String {
    case home
    case search
  }

  // MARK: SwiftUI Properties

  @Binding var selectedWebsite: Website

  @AppStorage("lastSelectedTabHentai365") private var selectedTab: Tabs = .home

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab(value: .home) {
        Hentai365HomeView(selectedWebsite: self.$selectedWebsite)
      } label: {
        Label("Hentai 365", systemImage: "house")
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
        website: .hentai365,
      )
    )
  }
}
