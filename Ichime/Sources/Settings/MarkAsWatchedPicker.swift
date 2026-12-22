import IchimeSettings
import SwiftUI

struct MarkAsWatchedPicker: View {
  // MARK: Properties

  let title: LocalizedStringKey
  let repository: MarkAsWatchedPreferenceRepository

  // MARK: Content Properties

  var body: some View {
    CheckmarkedPicker(
      self.title,
      selection: Binding(
        get: { self.repository.get() },
        set: { self.repository.update($0) },
      ),
    ) {
      ForEach(MarkAsWatchedPreference.allCases, id: \.self) { preference in
        Text(preference.title).tag(preference)
      }
    } currentValueLabel: {
      Text(self.repository.get().title)
    }
    #if os(tvOS)
      .pickerStyle(.navigationLink)
    #endif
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
