import Foundation
import IchimeSettings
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

  // MARK: Computed Properties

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
        Text(verbatim: "\(self.appName) \(self.appVersion) (\(self.appBuild)) \(self.isDebugBuild ? "Debug" : "")")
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
