import IchimeAnalytics
import IchimeCore
import SwiftUI

struct WebsiteSettingsView<AddressLink: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(WebsitePreferences.self) private var websitePreferences

  // MARK: Properties

  let website: Website
  let addressLink: AddressLink

  // MARK: Content Properties

  var body: some View {
    let preferences = self.websitePreferences[self.website]

    Form {
      Section("Адрес сайта") {
        self.addressLink
      }

      Section("Локализация") {
        NavigationLink("Переводы эпизодов") {
          Group {
            #if os(tvOS)
              TVTranslationSettingsView(website: self.website)
            #else
              TranslationSettingsView(website: self.website)
            #endif
          }
          .environment(preferences.episodeTranslations)
        }

        NavigationLink("Названия тайтлов") {
          Group {
            #if os(tvOS)
              TVTitleLanguageOrderView(website: self.website)
            #else
              TitleLanguageOrderView(website: self.website)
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
      self.reportAnalyticsEvent(.screenView(.settingsWebsite(website: self.website)))
    }
    .navigationTitle(Text(verbatim: self.website.title))
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}
