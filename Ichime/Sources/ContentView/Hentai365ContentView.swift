import IchimeAuthSession
import IchimeCore
import IchimeSettings
import SwiftUI

struct Hentai365ContentView: View {
  enum Tabs: String {
    case home
    case search
  }

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedTabHentai365") private var selectedTab: Tabs = .home

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab("Главная", systemImage: "house", value: .home) {
        NavigationStack {
          ScrollView(.vertical) {
            Text("Hentai 365")
          }
          .toolbar {
            ToolbarItem {
              ProfileButton(
                anime365BaseURLRepository: anime365BaseURLRepository,
                hentai365BaseURLRepository: hentai365BaseURLRepository,
                preferredTitleLanguageRepository: preferredTitleLanguageRepository,
                authSession: self.authSession,
                selectedWebsite: self.$selectedWebsite,
              )
            }
          }
          .navigationTitle(.init(verbatim: "Hentai 365"))
          .navigationSubtitle(.init(verbatim: hentai365BaseURLRepository.baseURL.host() ?? ""))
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
