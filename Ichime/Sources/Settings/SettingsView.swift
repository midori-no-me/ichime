import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeUtils
import SwiftUI

struct SettingsView: View {
  // MARK: SwiftUI Properties

  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss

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

      Section("Интеграции") {
        NavigationLink("Шикимори") {
          ShikimoriSettingsView()
        }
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
  let shikimoriBaseURLRepository = ShikimoriBaseURLRepository(userDefaults: defaults)

  NavigationStack {
    SettingsView()
  }
  .environment(Anime365BaseURLRepository(userDefaults: defaults))
  .environment(Hentai365BaseURLRepository(userDefaults: defaults))
  .environment(shikimoriBaseURLRepository)
  .environment(
    ShikimoriAuthModel(
      service: ShikimoriAuthService(clientID: ""),
      baseURLRepository: shikimoriBaseURLRepository,
    )
  )
  .environment(WebsitePreferences(userDefaults: defaults))
  .environment(PlaybackPlayerRepository(userDefaults: defaults))
  .environment(ImageQualityPreferenceRepository(userDefaults: defaults))
}
