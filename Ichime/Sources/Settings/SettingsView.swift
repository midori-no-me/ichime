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
  let anime365MarkAsWatchedRepository: MarkAsWatchedPreferenceRepository
  let hentai365MarkAsWatchedRepository: MarkAsWatchedPreferenceRepository
  let anime365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
  let hentai365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository

  // MARK: Content Properties

  var body: some View {
    Form {
      Section("Адреса сайтов") {
        Anime365BaseURLSettingNavigationLink(anime365BaseURLRepository: self.anime365BaseURLRepository)

        Hentai365BaseURLSettingNavigationLink(hentai365BaseURLRepository: self.hentai365BaseURLRepository)
      }

      Section("Приложение") {
        PlayerPicker()

        NavigationLink("Язык и локализация") {
          LocalizationSettingsView(
            preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
            anime365EpisodeTranslationRepository: self.anime365EpisodeTranslationRepository,
            hentai365EpisodeTranslationRepository: self.hentai365EpisodeTranslationRepository,
          )
        }

        NavigationLink("Прочее") {
          AdditionalSettingsView(shikimoriBaseURLRepository: self.shikimoriBaseURLRepository)
        }
      }

      Section("Отмечать просмотренным") {
        MarkAsWatchedPicker(title: "Anime 365", repository: self.anime365MarkAsWatchedRepository)
        MarkAsWatchedPicker(title: "Hentai 365", repository: self.hentai365MarkAsWatchedRepository)
      }

      Section {
      } header: {
        Text("О приложении")
      } footer: {
        Text(verbatim: "\(AppInfo.name) \(AppInfo.version) (\(AppInfo.build)) \(AppInfo.isDebugBuild ? "Debug" : "")")
      }
    }
    .navigationTitle("Настройки")
    #if !os(tvOS)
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
