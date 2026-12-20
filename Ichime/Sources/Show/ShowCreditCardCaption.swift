import SwiftUI

struct ShowCreditCardCaption: View {
  // MARK: SwiftUI Properties

  @Environment(\.locale) private var locale

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  let name: String
  let rolesRu: [String]
  let rolesEn: [String]
  let roleLineLimit: Int

  // MARK: Computed Properties

  private var localizedRoles: [String] {
    if self.locale.language.languageCode?.identifier == "ru" {
      return self.rolesRu.isEmpty ? self.rolesEn : self.rolesRu
    }
    return self.rolesEn.isEmpty ? self.rolesRu : self.rolesEn
  }

  // MARK: Content Properties

  var body: some View {
    let roles = self.localizedRoles

    VStack {
      Text(verbatim: self.name)
        .lineLimit(1, reservesSpace: true)
        .font(.caption)
        #if os(tvOS)
          .foregroundStyle(self.isFocused ? .primary : .secondary)
        #else
          .fontWeight(.semibold)
        #endif

      Text(verbatim: roles.joined(separator: ", "))
        .lineLimit(self.roleLineLimit, reservesSpace: true)
        .font(.caption)
        #if os(tvOS)
          .foregroundStyle(self.isFocused ? .secondary : .tertiary)
        #else
          .foregroundStyle(.secondary)
        #endif
        .accessibilityHidden(roles.isEmpty)
    }
    .multilineTextAlignment(.center)
  }
}
