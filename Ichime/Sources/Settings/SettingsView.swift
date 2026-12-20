import IchimeSettings
import IchimeUtils
import OrderedCollections
import SwiftUI

struct SettingsView: View {
  // MARK: SwiftUI Properties

  @Environment(\.dismiss) private var dismiss

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository

  // MARK: Content Properties

  var body: some View {
    Form {
      Section("Адреса сайтов") {
        Anime365BaseURLSettingNavigationLink(anime365BaseURLRepository: self.anime365BaseURLRepository)

        Hentai365BaseURLSettingNavigationLink(hentai365BaseURLRepository: self.hentai365BaseURLRepository)
      }

      Section("Приложение") {
        NavigationLink("Язык") {
          LocalizationSettingsView(preferredTitleLanguageRepository: self.preferredTitleLanguageRepository)
        }

        NavigationLink("Прочее") {
          AdditionalSettingsView(shikimoriBaseURLRepository: self.shikimoriBaseURLRepository)
        }
      }

      Section {
      } header: {
        Text("О приложении")
      } footer: {
        Text(verbatim: "\(AppInfo.name) \(AppInfo.version) (\(AppInfo.build)) \(AppInfo.isDebugBuild ? "Debug" : "")")
      }
    }
    .navigationTitle("Настройки")
    #if os(iOS)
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
}
