import IchimeSettings
import SwiftUI

struct AdditionalSettingsView: View {
  // MARK: Properties

  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository

  // MARK: Content Properties

  var body: some View {
    Form {
      Section {
        NavigationLink {
          ShikimoriBaseURLView(repository: self.shikimoriBaseURLRepository)
        } label: {
          HStack {
            Text(verbatim: "Шикимори")

            Spacer()

            Text(verbatim: self.shikimoriBaseURLRepository.baseURL.host() ?? "")
              .foregroundStyle(.secondary)
          }
        }
      } header: {
        Text("Адреса сайтов")
      } footer: {
        Text(
          "Данные из Шикимори используются для загрузки некоторых секций на главной, а также для получения информации о тайтлах, которой нет в Anime 365."
        )
      }
    }
    .navigationTitle("Прочее")
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}
