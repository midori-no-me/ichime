import IchimeSettings
import SwiftUI

struct MarkAsWatchedPicker: View {
  // MARK: SwiftUI Properties

  @Environment(MarkAsWatchedPreferenceRepository.self) private var repository

  // MARK: Content Properties

  var body: some View {
    CheckmarkedPicker(
      "Отмечать просмотренным",
      selection: Binding(
        get: { self.repository.get() },
        set: { self.repository.update($0) },
      ),
    ) {
      ForEach(MarkAsWatchedPreference.allCases, id: \.self) { preference in
        Text(preference.title).tag(preference)
      }
    }
    .pickerStyle(.inline)
    .labelsHidden()
  }
}

extension MarkAsWatchedPreference {
  fileprivate var title: LocalizedStringKey {
    switch self {
    case .automatic: "Автоматически"
    case .never: "Не отмечать"
    }
  }
}
