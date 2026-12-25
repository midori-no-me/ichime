import IchimeCore
import SwiftUI

struct WebsiteSettingsView<AddressLink: View>: View {
  // MARK: Properties

  let website: Website
  let preferences: WebsitePreferences
  let addressLink: AddressLink

  // MARK: Content Properties

  var body: some View {
    Form {
      Section("Адрес сайта") {
        self.addressLink
      }

      Section("Локализация") {
        NavigationLink("Переводы эпизодов") {
          #if os(tvOS)
            TVTranslationSettingsView(repository: self.preferences.episodeTranslations)
          #else
            TranslationSettingsView(repository: self.preferences.episodeTranslations)
          #endif
        }

        NavigationLink("Названия тайтлов") {
          #if os(tvOS)
            TVTitleLanguageOrderView(repository: self.preferences.titleLanguages)
          #else
            TitleLanguageOrderView(repository: self.preferences.titleLanguages)
          #endif
        }
      }

      Section {
        MarkAsWatchedPicker(repository: self.preferences.markAsWatched)
      } header: {
        Text("Отмечать эпизод просмотренным")
      } footer: {
        Text(
          "Системный плеер будет отмечать эпизод просмотренным, если досмотреть его до конца. При использовании сторонних плееров будет появляться уведомление с предложением отметить эпизод просмотренным."
        )
      }
    }
    .navigationTitle(Text(verbatim: self.website.title))
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}
