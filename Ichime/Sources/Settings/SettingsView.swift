import IchimeAnalytics
import IchimeCore
import IchimeSettings
import IchimeUtils
import SwiftUI

struct SettingsView: View {
  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let anime365Preferences: WebsitePreferences
  let hentai365Preferences: WebsitePreferences

  // MARK: Content Properties

  var body: some View {
    Form {
      Section("Настройки сайтов") {
        NavigationLink {
          WebsiteSettingsView(
            website: .anime365,
            preferences: self.anime365Preferences,
            addressLink: Anime365BaseURLSettingNavigationLink(
              anime365BaseURLRepository: self.anime365BaseURLRepository
            ),
          )
        } label: {
          Text(verbatim: Website.anime365.title)
        }

        NavigationLink {
          WebsiteSettingsView(
            website: .hentai365,
            preferences: self.hentai365Preferences,
            addressLink: Hentai365BaseURLSettingNavigationLink(
              hentai365BaseURLRepository: self.hentai365BaseURLRepository
            ),
          )
        } label: {
          Text(verbatim: Website.hentai365.title)
        }
      }

      Section("Видео") {
        PlayerPicker()
      }

      Section {
        NavigationLink {
          ShikimoriBaseURLView(repository: self.shikimoriBaseURLRepository)
        } label: {
          HStack {
            Text(verbatim: "Шикимори")

            Spacer()

            Text(verbatim: self.shikimoriBaseURLRepository.baseURL.host() ?? "")
              .foregroundStyle(.secondary)
          }
        }
      } header: {
        Text("Адреса прочих сайтов")
      } footer: {
        Text(
          "Данные из Шикимори используются для загрузки некоторых секций на главной, а также для получения информации о тайтлах, которой нет в Anime 365."
        )
      }

      Section {
        #if !os(tvOS)
          Link("GitHub", destination: URL(string: "https://github.com/midori-no-me/ichime")!)
        #endif
      } header: {
        Text("О приложении")
      } footer: {
        Text(verbatim: "\(AppInfo.name) \(AppInfo.version) (\(AppInfo.build)) \(AppInfo.isDebugBuild ? "Debug" : "")")
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.settings))
    }
    .navigationTitle("Настройки")
    #if os(iOS)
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
}

#Preview {
  let defaults = UserDefaults(suiteName: "SettingsPreview") ?? .standard

  NavigationStack {
    SettingsView(
      anime365BaseURLRepository: Anime365BaseURLRepository(userDefaults: defaults),
      hentai365BaseURLRepository: Hentai365BaseURLRepository(userDefaults: defaults),
      shikimoriBaseURLRepository: ShikimoriBaseURLRepository(userDefaults: defaults),
      anime365Preferences: WebsitePreferences(website: .anime365, userDefaults: defaults),
      hentai365Preferences: WebsitePreferences(website: .hentai365, userDefaults: defaults),
    )
  }
  .environment(PlaybackPlayerRepository(userDefaults: defaults))
}
