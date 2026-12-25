import IchimeSettings
import SwiftUI

struct LocalizationSettingsView: View {
  // MARK: Properties

  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let anime365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
  let hentai365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository

  // MARK: Content Properties

  var body: some View {
    Form {
      Section("Переводы эпизодов") {
        self.episodeTranslationLink("Anime 365", repository: self.anime365EpisodeTranslationRepository)
        self.episodeTranslationLink("Hentai 365", repository: self.hentai365EpisodeTranslationRepository)
      }

      Section {
        NavigationLink("Названия тайтлов") {
          #if os(tvOS)
            TVTitleLanguageOrderView(repository: self.preferredTitleLanguageRepository)
          #else
            TitleLanguageOrderView(repository: self.preferredTitleLanguageRepository)
          #endif
        }
      }

      Section {
        Button("Открыть настройки") {
          if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
          }
        }
      } footer: {
        Text("Язык самого приложения можно поменять в настройках системы.")
      }
    }
    .navigationTitle("Язык и локализация")
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }

  // MARK: Content Methods

  private func episodeTranslationLink(
    _ title: String,
    repository: EpisodeTranslationPreferencesRepository,
  ) -> some View {
    NavigationLink {
      #if os(tvOS)
        TVTranslationSettingsView(repository: repository)
      #else
        TranslationSettingsView(repository: repository)
      #endif
    } label: {
      Text(verbatim: title)
    }
  }
}
