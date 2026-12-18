import IchimeSettings
import SwiftUI

struct LocalizationSettingsView: View {
  // MARK: Properties

  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository

  // MARK: Content Properties

  var body: some View {
    Form {
      PreferredTitleLanguagePicker(preferredTitleLanguageRepository: self.preferredTitleLanguageRepository)
        .pickerStyle(.inline)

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
    .navigationTitle("Язык")  // swift-format-ignore: RemoveLine
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}
