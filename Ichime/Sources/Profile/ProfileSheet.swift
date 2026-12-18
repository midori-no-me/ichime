import IchimeAuthSession
import IchimeCore
import IchimeSettings
import SwiftUI

struct ProfileSheet: View {
  // MARK: SwiftUI Properties

  @Environment(\.dismiss) private var dismiss

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let authSession: AuthSession
  let website: Website

  // MARK: Computed Properties

  private var navigationTitle: Text {
    if let name = authSession.currentUser?.name {
      return .init(verbatim: name)
    }

    return .init("Профиль")
  }

  // MARK: Content Properties

  var body: some View {
    ZStack {
      if let currentUser = authSession.currentUser {
        List {
          Section {
            HStack {
              Text("Премиум")

              Spacer()

              Text(verbatim: self.premiumDescription(currentUser: currentUser))
                .foregroundStyle(.secondary)
            }
          }

          Section {
            Button("Выйти", role: .destructive) {
              self.dismiss()

              self.authSession.signOut()
            }
          }
        }
        .refreshable {
          try? await self.authSession.refresh(
            baseURL: self.website.baseURL(
              anime365: self.anime365BaseURLRepository,
              hentai365: self.hentai365BaseURLRepository
            )
          )
        }
      }
    }
    .navigationTitle(self.navigationTitle)
    #if os(iOS)
      .toolbarTitleDisplayMode(.large)
      .navigationBarTitleDisplayMode(.inline)
    #endif
    .toolbar {
      ToolbarItem(placement: .cancellationAction) {
        Button(role: .close) {
          self.dismiss()
        }
      }
    }
  }

  // MARK: Functions

  private func premiumDescription(currentUser: CurrentUser) -> String {
    if currentUser.isPremium, let premiumUntil = currentUser.premiumUntil {
      .init(localized: "до \(premiumUntil.formatted())")
    }
    else {
      .init(localized: "не активен")
    }
  }
}
