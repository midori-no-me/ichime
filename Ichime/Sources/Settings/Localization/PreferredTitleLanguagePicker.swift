import IchimeSettings
import SwiftUI

struct PreferredTitleLanguagePicker: View {
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository

  var body: some View {
    Picker(
      "Язык названия тайтлов",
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
        Text(language.title).tag(language)
      }
    }
  }
}
