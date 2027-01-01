import AuthenticationServices
import IchimeAnalytics
import IchimeSettings
import SwiftUI

struct ShikimoriSettingsView: View {
  // MARK: Nested Types

  private struct DetailsPresentation: Identifiable {
    let id = UUID()
  }

  // MARK: SwiftUI Properties

  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.webAuthenticationSession) private var webAuthenticationSession
  @Environment(.shikimoriBaseURLRepository) private var baseURLRepository
  @Environment(ShikimoriAuthModel.self) private var authModel
  @State private var authError: (any Error)?
  @State private var details: DetailsPresentation?

  // MARK: Properties

  #if os(tvOS)
    private let logoSize: CGFloat = 80
    private let logoPadding: CGFloat = 16
    private let logoCornerRadius: CGFloat = 24
  #else
    private let logoSize: CGFloat = 40
    private let logoPadding: CGFloat = 8
    private let logoCornerRadius: CGFloat = 16
  #endif

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.baseURLRepository.baseURL

    Form {
      VStack(alignment: .leading, spacing: 16) {
        let outline = RoundedRectangle(cornerRadius: self.logoCornerRadius, style: .continuous)

        Image(.shikimoriLogo)
          .resizable()
          .scaledToFit()
          .frame(width: self.logoSize, height: self.logoSize)
          .foregroundStyle(.primary)
          .padding(self.logoPadding)
          .overlay {
            // Clipping a centered stroke leaves a one-point border inside the outline.
            outline.stroke(.quinary, lineWidth: 2)
          }
          .clipShape(outline)

        Text("Интеграция с Шикимори")
          .fontWeight(.bold)

        Text(
          "Приложение использует Шикимори для получения данных, которых нет в Anime 365 и Hentai 365. Для работы некоторых возможностей приложения может потребоваться вход в аккаунт Шикимори."
        )
        .foregroundStyle(.secondary)

        VStack {
          Button("Подробнее...") {
            self.details = DetailsPresentation()
          }
          #if os(tvOS)
            .buttonStyle(.glass)
          #else
            .buttonStyle(.borderless)
          #endif
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
      }
      #if os(tvOS)
        .padding()
      #endif

      Section {
        if let accountName = self.authModel.accountName {
          LabeledContent("Аккаунт", value: accountName)
          Button("Выйти из Шикимори", role: .destructive, action: self.signOut)
        }
        else if self.authModel.canSignIn {
          Button(
            self.authModel.isSigningIn ? "Вход…" : "Войти в Шикимори",
            action: self.signIn,
          )
          .disabled(self.authModel.isSigningIn)
        }
      }

      Section {
        NavigationLink {
          ShikimoriBaseURLView(baseURL: baseURL)
        } label: {
          HStack {
            Text("Адрес сайта")

            Spacer()

            Text(verbatim: baseURL.host() ?? "")
              .foregroundStyle(.secondary)
          }
        }
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.settingsShikimori))
    }
    .alert(error: self.$authError) {
      Button("Закрыть", role: .cancel) {}
    }
    .adaptiveSheet(item: self.$details) { details in
      TextDetailsSheet(title: Text("Интеграция с Шикимори")) {
        self.integrationDetails()
      }
      .onAppear {
        self.reportAnalyticsEvent(.screenView(.settingsShikimoriDetails))
      }
    }
    .navigationTitle("Шикимори")
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }

  // MARK: Content Methods

  private func integrationDetails() -> some View {
    VStack(alignment: .leading, spacing: 24) {
      VStack(alignment: .leading, spacing: 16) {
        Text("Как Ichime использует Шикимори?")
          .fontWeight(.bold)

        Group {
          Text("Приложение использует Шикимори для получения данных, которых нет в Anime 365 и Hentai 365.")

          Text(
            "На главном экране Anime 365: данные из Шикимори используются для загрузки секций «Наиболее популярные», «Самые ожидаемые» и секция следующего сезона."
          )

          Text(
            "На главном экране Hentai 365: данные из Шикимори используются для загрузки секций «Случайные», «Наиболее популярные» и «Самые ожидаемые»."
          )

          Text("Данные из Шикимори используются для получения календаря.")

          Text(
            "При открытии экрана тайтла из Шикимори также запрашиваются дата выхода следующего эпизода, возрастной рейтинг, первоисточник, средняя длительность эпизода, дата премьеры, студии, персонажи, люди и связанные тайтлы."
          )
        }
        .foregroundStyle(.secondary)
      }

      VStack(alignment: .leading, spacing: 16) {
        Text("Нужно ли входить в свой аккаунт?")
          .fontWeight(.bold)

        Group {
          Text("Не обязательно.")

          Text(
            "Шикимори не возвращает информацию о тайтлах для взрослых, а также запрещенные на территории РФ тайтлы, если пользователь не авторизован."
          )

          Text(
            "Если вы не войдете в свой аккаунт, то у таких тайтлов будут отстутствовать дополнительные данные, а также на главном экране Hentai 365 секции «Случайные», «Наиболее популярные» и «Самые ожидаемые» отображаться не будут."
          )
        }
        .foregroundStyle(.secondary)
      }

      VStack(alignment: .leading, spacing: 16) {
        Text("Как приложение будет использовать мой аккаунт?")
          .fontWeight(.bold)

        Group {
          Text("Аккаунт используется только для получения недостающей информации о тайтлах.")

          Text(
            "Приложение не читает ваши списки и не редактирует их. И не совершает каких-либо действий от имени вашего аккаунта."
          )
        }
        .foregroundStyle(.secondary)
      }

      VStack(alignment: .leading, spacing: 16) {
        Text("Нужно ли настраивать в Anime 365 и Hentai 365 вход через Шикимори или синхронизацию списка?")
          .fontWeight(.bold)

        Group {
          Text("Нет.")

          Text(
            "Вы можете использовать любой аккаунт Шикимори. Не обязательно использовать тот же, который вы используете для входа в Anime 365, или для синхронизации списка. Настраивать вход через Шикимори или синхронизацию списка также не обязательно."
          )
        }
        .foregroundStyle(.secondary)
      }
    }
  }

  // MARK: Functions

  private func signIn() {
    Task {
      do {
        try await self.authModel.signIn(using: self.webAuthenticationSession)
      }
      catch {
        self.authError = error
      }
    }
  }

  private func signOut() {
    Task {
      do {
        try await self.authModel.signOut()
      }
      catch {
        self.authError = error
      }
    }
  }
}
