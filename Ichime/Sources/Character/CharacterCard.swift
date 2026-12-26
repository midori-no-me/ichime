import SwiftUI

struct CharacterCard: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  let imageURL: URL?
  let smallImageURL: URL?
  let name: String
  let rolesRu: [String]
  let rolesEn: [String]

  #if !os(tvOS)
    private let cornerRadius: CGFloat = 12
  #endif

  private let imageAspectRatio: CGFloat = 0.7123

  // MARK: Content Properties

  var body: some View {
    #if os(tvOS)
      self.poster
      self.caption
    #else
      VStack {
        self.poster
        self.caption
      }
      .contentShape(Rectangle())
    #endif
  }

  private var poster: some View {
    Color.clear
      .aspectRatio(self.imageAspectRatio, contentMode: .fit)
      .fixedSize(horizontal: false, vertical: true)
      .background(.quaternary)
      .overlay {
        NetworkAwareAsyncImage(
          url: self.imageURL,
          reducedQualityURL: self.smallImageURL,
          transaction: .init(animation: .default),
        ) { phase in
          if let image = phase.image {
            image.resizable()
              .scaledToFill()
          }
          else if phase.error != nil {
            Image(systemName: "photo.trianglebadge.exclamationmark")
              .font(.title2)
              #if os(tvOS)
                .foregroundStyle(self.isFocused ? .primary : .secondary)
              #else
                .foregroundStyle(.secondary)
              #endif
          }
          else {
            Image(systemName: "person.fill")
              .font(.title2)
              #if os(tvOS)
                .foregroundStyle(self.isFocused ? .primary : .secondary)
              #else
                .foregroundStyle(.secondary)
              #endif
          }
        }
      }
      #if os(tvOS)
        .hoverEffect(.highlight)
      #else
        .overlay {
          RoundedRectangle(cornerRadius: self.cornerRadius, style: .circular)
          .strokeBorder(.quinary, lineWidth: 1)
        }
        .clipShape(.rect(cornerRadius: self.cornerRadius, style: .circular))
      #endif
      .accessibilityHidden(true)
  }

  private var caption: some View {
    ShowCreditCardCaption(name: self.name, rolesRu: self.rolesRu, rolesEn: self.rolesEn, roleLineLimit: 1)
  }
}
