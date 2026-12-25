import IchimeAnalytics
import IchimeSettings
import SwiftUI

struct Anime365BaseURLView: View {
  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss
  @State private var baseURLText: String

  // MARK: Properties

  let repository: Anime365BaseURLRepository

  private let knownMirrors: [String] = [
    "https://smotret-anime.co",
    "https://smotretanime.co",
    "https://smotret-anime.com",
    "https://smotret-anime.org",
    "https://smotret-anime.app",
  ]

  // MARK: Lifecycle

  init(repository: Anime365BaseURLRepository) {
    self.repository = repository
    self._baseURLText = State(initialValue: repository.baseURL.absoluteString)
  }

  // MARK: Content Properties

  var body: some View {
    let parsing = Result { try BaseURL.parse(self.baseURLText) }
    let baseURL = try? parsing.get()

    Form {
      Section {
        TextField("Адрес сайта", text: self.$baseURLText, prompt: Text(verbatim: "https://smotret-anime.app"))
          .textContentType(.URL)
          .autocorrectionDisabled()
          #if !os(macOS)
            .keyboardType(.URL)
            .textInputAutocapitalization(.never)
          #endif

        if !self.baseURLText.isEmpty, case .failure(let error) = parsing {
          VStack {
            Group {
              Text("Ошибка в адресе сайта")
                .foregroundStyle(.secondary)
                .font(.caption)

              Text(verbatim: error.localizedDescription)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
          }
        }
      } footer: {
        Text("Укажите в формате `https://smotret-anime.app`.")
      }

      Section("Известные зеркала сайта") {
        ForEach(self.knownMirrors.sorted(), id: \.self) { mirrorURL in
          Button(action: {
            withAnimation {
              self.baseURLText = mirrorURL
            }
          }) {
            Text(verbatim: mirrorURL)
          }
        }
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.settingsWebsiteDomain(website: .anime365)))
    }
    .navigationTitle("Адрес Anime 365")
    #if os(iOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
    .toolbar {
      ToolbarItem(placement: .confirmationAction) {
        Button("Сохранить") {
          guard let baseURL else { return }

          withAnimation {
            self.repository.update(baseURL)
          }

          self.dismiss()
        }
        .disabled(baseURL == nil)
      }
    }
  }
}
