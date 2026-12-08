import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import SwiftUI

struct Anime365ContentView: View {
  enum Tabs: String {
    case home
    case calendar
    case myLists
    case search
  }

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession
  let currentlyWatchingService: CurrentlyWatchingService

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedTabAnime365") private var selectedTab: Tabs = .home

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    TabView(selection: self.$selectedTab) {
      Tab("Главная", systemImage: "house", value: .home) {
        NavigationStack {
          ScrollView(.vertical) {
            VStack(spacing: 24) {
              if self.authSession.currentUser != nil {
                CurrentlyWatchingSection(
                  service: self.currentlyWatchingService,
                  preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
                )
                .id(self.anime365BaseURLRepository.baseURL)
              }
              if self.authSession.currentUser != nil {
                CurrentlyWatchingSection(
                  service: self.currentlyWatchingService,
                  preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
                )
                .id(self.anime365BaseURLRepository.baseURL)
              }
            }
            .padding(.horizontal)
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
          .navigationTitle(.init(verbatim: "Anime 365"))
          .navigationSubtitle(.init(verbatim: anime365BaseURLRepository.baseURL.host() ?? ""))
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
