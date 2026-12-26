import IchimeAnalytics
import IchimeCore
import IchimeSettings
import IchimeUtils
import SwiftUI

struct SettingsView: View {
  // MARK: SwiftUI Properties

  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss

  @Environment(.shikimoriBaseURLRepository) private var shikimoriBaseURLRepository

  // MARK: Content Properties

  var body: some View {
    Form {
      Section("Настройки сайтов") {
        NavigationLink {
          WebsiteSettingsView(addressLink: Anime365BaseURLSettingNavigationLink())
            .environment(\.activeWebsite, .anime365)
        } label: {
          Text(verbatim: Website.anime365.title)
        }

        NavigationLink {
          WebsiteSettingsView(addressLink: Hentai365BaseURLSettingNavigationLink())
            .environment(\.activeWebsite, .hentai365)
        } label: {
          Text(verbatim: Website.hentai365.title)
        }
      }

      Section("Изображения") {
        NavigationLink("Миниатюры") {
          ImageThumbnailsSettingsView()
        }
      }

      Section("Видео") {
        PlayerPicker()
      }

      Section {
        NavigationLink {
          ShikimoriBaseURLView(baseURL: self.shikimoriBaseURLRepository.baseURL)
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
    SettingsView()
  }
  .environment(Anime365BaseURLRepository(userDefaults: defaults))
  .environment(Hentai365BaseURLRepository(userDefaults: defaults))
  .environment(ShikimoriBaseURLRepository(userDefaults: defaults))
  .environment(WebsitePreferences(userDefaults: defaults))
  .environment(PlaybackPlayerRepository(userDefaults: defaults))
  .environment(ImageQualityPreferenceRepository(userDefaults: defaults))
}
