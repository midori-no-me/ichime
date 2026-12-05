import SwiftUI

struct SignInSheet: View {
  // MARK: SwiftUI Properties

  @Environment(\.dismiss) private var dismiss
  @State private var email = ""
  @State private var password = ""
  @State private var signInError: Error?

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let authSession: AuthSession
  let website: Website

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
          NavigationLink {
            Anime365BaseURLView(repository: self.anime365BaseURLRepository)
          } label: {
            HStack {
              Text(verbatim: "Anime 365")

              Spacer()

              Text(verbatim: self.anime365BaseURLRepository.baseURL.host() ?? "")
                .foregroundStyle(.secondary)
            }
          }
        case .hentai365:
          NavigationLink {
            Hentai365BaseURLView(repository: self.hentai365BaseURLRepository)
          } label: {
            HStack {
              Text(verbatim: "Hentai 365")

              Spacer()

              Text(verbatim: self.hentai365BaseURLRepository.baseURL.host() ?? "")
                .foregroundStyle(.secondary)
            }
          }
        }
      } footer: {
        Text("Если испытываете трудности со входом, попробуйте поменять адрес сайта.")
      }
    }
    .navigationTitle("Вход")
    .navigationBarTitleDisplayMode(.inline)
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
      ToolbarItem(placement: .cancellationAction) {
        Button(role: .close) {
          self.dismiss()
        }
      }

      ToolbarItem(placement: .confirmationAction) {
        Button("Войти") {
          let email = self.trimmedEmail
          let password = self.password
          let baseURL = self.website.baseURL(
            anime365: self.anime365BaseURLRepository,
            hentai365: self.hentai365BaseURLRepository,
          )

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
