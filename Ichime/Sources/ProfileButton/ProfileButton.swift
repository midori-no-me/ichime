import IchimeAuthSession
import IchimeCore
import IchimeSettings
import SwiftUI

struct ProfileButton: View {
  // MARK: Nested Types

  private enum Sheet: String, Identifiable {
    case signIn
    case profile
    case settings

    // MARK: Computed Properties

    var id: Self { self }
  }

  // MARK: SwiftUI Properties

  @State private var sheet: Sheet?

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession

  @Binding var selectedWebsite: Website

  // MARK: Content Properties

  var body: some View {
    let currentUser = self.authSession.currentUser
    let name = currentUser?.name

    Menu {
      Button {
        self.sheet = currentUser == nil ? .signIn : .profile
      } label: {
        if let name, !name.isEmpty {
          Text(verbatim: name)
        }
        else if currentUser == nil {
          Text("Войти")
        }
        else {
          Text("Профиль")
        }
      }

      WebsitePicker(selectedWebsite: self.$selectedWebsite)
        .pickerStyle(.inline)

      Button("Настройки") {
        self.sheet = .settings
      }
    } label: {
      if let name, !name.isEmpty {
        InitialsLabel(name: name)
      }
      else {
        Label("Профиль", systemImage: "person.crop.circle.badge.plus")
          #if os(tvOS)
            .labelStyle(.iconOnly)
          #endif
      }
    }
    .sheet(item: self.$sheet) { sheet in
      NavigationStack {
        switch sheet {
        case .signIn:
          SignInSheet(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            authSession: self.authSession,
            website: self.selectedWebsite,
          )
        case .profile:
          ProfileSheet(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            authSession: self.authSession,
            website: self.selectedWebsite,
          )
        case .settings:
          SettingsView(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
            preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
          )
        }
      }
    }
  }
}
