import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import IchimeSettings
import SwiftUI

struct SignInSheet: View {
  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @State private var email = ""
  @State private var password = ""
  @State private var signInError: Error?

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let authSession: AuthSession
  let website: Website
  var showsCloseButton = true

  // MARK: Computed Properties

  private var trimmedEmail: String {
    self.email.trimmingCharacters(in: .whitespacesAndNewlines)
  }

  // MARK: Content Properties

  var body: some View {
    Form {
      Section {
        TextField("Электронная почта", text: self.$email)
          .textContentType(.username)
          .keyboardType(.emailAddress)
          .textInputAutocapitalization(.never)
          .autocorrectionDisabled()

        SecureField("Пароль", text: self.$password)
          .textContentType(.password)
      } footer: {
        Text("Вход через социальные сети не поддерживается. Необходимо установить пароль на сайте.")
      }

      Section {
        switch self.website {
        case .anime365:
          Anime365BaseURLSettingNavigationLink(anime365BaseURLRepository: self.anime365BaseURLRepository)
        case .hentai365:
          Hentai365BaseURLSettingNavigationLink(hentai365BaseURLRepository: self.hentai365BaseURLRepository)
        }
      } footer: {
        Text("Если испытываете трудности со входом, попробуйте поменять адрес сайта.")
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.signIn))
    }
    .navigationTitle("Вход")
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
    .alert(error: self.$signInError) { _ in
      Button(role: .close) {
        self.signInError = nil
      }
    } message: { error in
      if let reason = (error as? any LocalizedError)?.failureReason {
        Text(reason)
      }
    }
    .toolbar {
      if self.showsCloseButton {
        ToolbarItem(placement: .cancellationAction) {
          Button(role: .close) {
            self.dismiss()
          }
        }
      }

      ToolbarItem(placement: .confirmationAction) {
        Button("Войти") {
          let email = self.trimmedEmail
          let password = self.password
          let baseURL = self.websiteBaseURLs[self.website]

          Task {
            do {
              try await self.authSession.signIn(baseURL: baseURL, email: email, password: password)

              if case .signedIn = self.authSession.state {
                self.dismiss()
              }
            }
            catch {
              if let issueError = error as? IssueAccessTokenError, case .credentialsRejected = issueError,
                self.password == password
              {
                self.password = ""
              }

              self.signInError = error
            }
          }
        }
        .buttonStyle(.borderedProminent)
        .disabled(self.trimmedEmail.isEmpty || self.password.isEmpty || self.authSession.isSigningIn)
      }
    }
  }
}
