import IchimeAnalytics
import IchimeSettings
import SwiftUI

struct ShikimoriBaseURLView: View {
  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss
  @State private var baseURLText: String

  // MARK: Properties

  let repository: ShikimoriBaseURLRepository

  // MARK: Lifecycle

  init(repository: ShikimoriBaseURLRepository) {
    self.repository = repository
    self._baseURLText = State(initialValue: repository.baseURL.absoluteString)
  }

  // MARK: Content Properties

  var body: some View {
    let parsing = Result { try BaseURL.parse(self.baseURLText) }
    let baseURL = try? parsing.get()
    let defaultAddress = ShikimoriBaseURLRepository.defaultValue.absoluteString

    Form {
      Section {
        TextField("Адрес сайта", text: self.$baseURLText, prompt: Text(verbatim: defaultAddress))
          .textContentType(.URL)
          .autocorrectionDisabled()
          #if !os(macOS)
            .keyboardType(.URL)
            .textInputAutocapitalization(.never)
          #endif

        if !self.baseURLText.isEmpty, case .failure(let error) = parsing {
          VStack(alignment: .leading) {
            Text("Ошибка в адресе сайта")
              .foregroundStyle(.secondary)
              .font(.caption)

            Text(verbatim: error.localizedDescription)
          }
        }
      } footer: {
        Text("Укажите в формате `\(defaultAddress)`.")
      }

      Button("Восстановить адрес по умолчанию") {
        withAnimation {
          self.baseURLText = defaultAddress
        }
      }
      .disabled(self.baseURLText == defaultAddress)
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.settingsShikimoriDomain))
    }
    .navigationTitle("Адрес Шикимори")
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
