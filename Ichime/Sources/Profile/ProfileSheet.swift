import SwiftUI

struct ProfileSheet: View {
  // MARK: SwiftUI Properties

  @Environment(\.dismiss) private var dismiss

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let authSession: AuthSession
  let website: Website

  // MARK: Content Properties

  private var navigationTitle: Text {
    if let name = authSession.currentUser?.name {
      return .init(verbatim: name)
    }

    return .init("Профиль")
  }

  private func premiumValue(currentUser: CurrentUser) -> String {
    if currentUser.isPremium, let premiumUntil = currentUser.premiumUntil {
      .init(localized: "до \(premiumUntil.formatted())")
    } else {
      .init(localized: "не активен")
    }
  }

  var body: some View {
    ZStack {
      if let currentUser = authSession.currentUser {
        List {
          Section {
            HStack {
              Text("Премиум")

              Spacer()

              Text(verbatim: premiumValue(currentUser: currentUser))
                .foregroundStyle(.secondary)
            }
          }

          Section {
            Button("Выйти", role: .destructive) {
              self.authSession.signOut()

              self.dismiss()
            }
          }
        }
      }
    }
    .navigationTitle(self.navigationTitle)
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .cancellationAction) {
        Button(role: .close) {
          self.dismiss()
        }
      }
    }
  }
}
