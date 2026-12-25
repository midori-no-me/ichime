import IchimeAnalytics
import IchimeCore
import SwiftUI

struct WebsiteSettingsView<AddressLink: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent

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
            TVTranslationSettingsView(repository: self.preferences.episodeTranslations, website: self.website)
          #else
            TranslationSettingsView(repository: self.preferences.episodeTranslations, website: self.website)
          #endif
        }

        NavigationLink("Названия тайтлов") {
          #if os(tvOS)
            TVTitleLanguageOrderView(repository: self.preferences.titleLanguages, website: self.website)
          #else
            TitleLanguageOrderView(repository: self.preferences.titleLanguages, website: self.website)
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
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.settingsWebsite(website: self.website)))
    }
    .navigationTitle(Text(verbatim: self.website.title))
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}
