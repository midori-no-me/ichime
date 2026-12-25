import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import SwiftUI

struct ProfileSheet: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(.authSession) private var authSession
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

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
          try? await self.authSession.refresh(baseURL: self.websiteBaseURLs[self.activeWebsite])
        }
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.profile))
    }
    .navigationTitle(self.navigationTitle)
    #if os(iOS)
      .toolbarTitleDisplayMode(.large)
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button(role: .close) {
            self.dismiss()
          }
        }
      }
    #endif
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
