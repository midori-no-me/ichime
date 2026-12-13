import Foundation
import IchimeSettings
import OrderedCollections
import SwiftUI

struct SettingsView: View {
  @Environment(\.dismiss) private var dismiss

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository

  private var appName: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? Bundle.main.object(
      forInfoDictionaryKey: "CFBundleName"
    ) as? String ?? "Unknown"
  }

  private var appVersion: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0"
  }

  private var appBuild: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0" }

  private var isDebugBuild: Bool {
    #if DEBUG
      true
    #else
      false
    #endif
  }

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
        Text(verbatim: "\(self.appName) \(self.appVersion) (\(self.appBuild)) \(self.isDebugBuild ? "Debug" : "")")
      }
    }
    .navigationTitle("Настройки")
    #if !os(macOS)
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
