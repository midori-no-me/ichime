import IchimeAnalytics
import IchimeCore
import SwiftUI

struct WebsiteSettingsView<AddressLink: View>: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(.websitePreferences) private var websitePreferences

  // MARK: Properties

  let addressLink: AddressLink

  // MARK: Content Properties

  var body: some View {
    let preferences = self.websitePreferences[self.activeWebsite]

    Form {
      Section("Адрес сайта") {
        self.addressLink
      }

      Section("Локализация") {
        NavigationLink("Переводы эпизодов") {
          Group {
            #if os(tvOS)
              TVTranslationSettingsView()
            #else
              TranslationSettingsView()
            #endif
          }
          .environment(preferences.episodeTranslations)
        }

        NavigationLink("Названия тайтлов") {
          Group {
            #if os(tvOS)
              TVTitleLanguageOrderView()
            #else
              TitleLanguageOrderView()
            #endif
          }
          .environment(preferences.titleLanguages)
        }
      }

      Section {
        MarkAsWatchedPicker()
          .environment(preferences.markAsWatched)
      } header: {
        Text("Отмечать эпизод просмотренным")
      } footer: {
        Text(
          "Системный плеер будет отмечать эпизод просмотренным, если досмотреть его до конца. При использовании сторонних плееров будет появляться уведомление с предложением отметить эпизод просмотренным."
        )
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.settingsWebsite(website: self.activeWebsite)))
    }
    .navigationTitle(Text(verbatim: self.activeWebsite.title))
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}
