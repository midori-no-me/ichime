import SwiftUI

struct Anime365BaseURLView: View {
  @Environment(\.dismiss) private var dismiss
  @State private var baseURLText: String

  let repository: Anime365BaseURLRepository

  private let knownMirrors: [String] = [
    "https://smotret-anime.co",
    "https://smotretanime.co",
    "https://smotret-anime.com",
    "https://smotret-anime.org",
    "https://smotret-anime.app",
  ]

  private var parsedBaseURL: Result<URL, Error> {
    Result {
      let url = try URL(self.baseURLText.trimmingCharacters(in: .whitespacesAndNewlines), strategy: .url)

      guard let scheme = url.scheme?.lowercased(), ["http", "https"].contains(scheme) else {
        throw BaseURLValidationError.unsupportedScheme
      }

      if url.host() == nil {
        throw BaseURLValidationError.missingHost
      }

      return url
    }
  }

  init(repository: Anime365BaseURLRepository) {
    self.repository = repository
    self._baseURLText = State(initialValue: repository.baseURL.absoluteString)
  }

  var body: some View {
    let parsing = self.parsedBaseURL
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
    .navigationTitle("Адрес Anime 365")
    #if !os(macOS)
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
