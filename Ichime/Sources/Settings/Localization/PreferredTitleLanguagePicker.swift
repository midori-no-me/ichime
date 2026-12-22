import IchimeSettings
import SwiftUI

struct PreferredTitleLanguagePicker: View {
  // MARK: Properties

  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository

  // MARK: Content Properties

  var body: some View {
    CheckmarkedPicker(
      selection: Binding(
        get: { self.preferredTitleLanguageRepository.get() },
        set: { value in
          withAnimation {
            self.preferredTitleLanguageRepository.update(value)
          }
        },
      ),
    ) {
      ForEach(PreferredTitleLanguage.allCases) { language in
        Text(language.title)
      }
    } label: {
      Text("Язык названия тайтлов")
    }
  }
}
