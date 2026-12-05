import SwiftUI

struct ProfileSheet: View {
  // MARK: Nested Types

  private struct LoadRequest: Equatable {
    let state: AuthSession.State
    let baseURL: URL
    let attempt: Int
  }

  // MARK: SwiftUI Properties

  @Environment(\.dismiss) private var dismiss
  @State private var attempt = 0
  @State private var loadedSession: UUID?
  @State private var loadError: GetCurrentUserError?
  @State private var signOutError: String?

  // MARK: Properties

  let authSession: AuthSession
  let baseURL: URL

  // MARK: Content Properties

  var body: some View {
    let request = LoadRequest(state: self.authSession.state, baseURL: self.baseURL, attempt: self.attempt)
    Group {
      switch request.state {
      case .restoring:
        ProgressView()
      case .unavailable:
        ContentUnavailableView {
          Label("Не удалось восстановить сеанс.", systemImage: "exclamationmark.circle")
        } actions: {
          Button("Повторить") { self.authSession.restore() }
        }
      case .signedOut:
        EmptyView()
      case .signedIn(let id):
        self.profile(sessionID: id)
      }
    }
    .navigationTitle("Профиль")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar {
      ToolbarItem(placement: .confirmationAction) {
        Button("Готово") { self.dismiss() }
      }
    }
    .task(id: request) {
      guard case .signedIn(let id) = request.state else { return }
      await self.loadProfile(sessionID: id, baseURL: request.baseURL)
    }
    .onChange(of: self.authSession.state, initial: true) { _, state in
      if state == .signedOut {
        self.dismiss()
      }
    }
    .alert("Не удалось выйти", item: self.$signOutError) { _ in
      Button("ОК", role: .cancel) {}
    } message: { reason in
      Text(reason)
    }
  }

  // MARK: Content Methods

  private func profile(sessionID: UUID) -> some View {
    Form {
      if self.loadedSession == sessionID, let user = self.authSession.currentUser {
        Section {
          LabeledContent("Имя", value: user.name)
          if let isPremium = user.isPremium {
            LabeledContent("Premium") {
              Text(isPremium ? "Активен" : "Неактивен")
            }
            if isPremium, let premiumUntil = user.premiumUntil {
              LabeledContent("Действует до") {
                Text(premiumUntil, format: .dateTime.day().month().year().hour().minute())
              }
            }
          }
        }
      }
      else if let loadError = self.loadError {
        Section {
          Text(loadError.localizedDescription)
          if let reason = loadError.failureReason {
            Text(reason)
          }
          Button("Повторить") {
            self.loadError = nil
            self.attempt += 1
          }
        }
      }
      else {
        ProgressView("Загрузка профиля")
      }

      Section {
        Button("Выйти", role: .destructive) {
          do {
            try self.authSession.signOut()
          }
          catch {
            self.signOutError = error.localizedDescription
          }
        }
      }
    }
  }

  // MARK: Functions

  private func loadProfile(sessionID: UUID, baseURL: URL) async {
    self.loadedSession = nil
    self.loadError = nil
    do {
      try await self.authSession.refresh(baseURL: baseURL)
      guard !Task.isCancelled, self.authSession.state == .signedIn(sessionID) else { return }
      self.loadedSession = sessionID
    }
    catch {
      guard !Task.isCancelled, self.authSession.state == .signedIn(sessionID) else { return }
      self.loadError = error as? GetCurrentUserError ?? .unexpected(underlyingError: error)
    }
  }
}
