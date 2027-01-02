import SwiftUI

struct CharacterCard: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  private let imageURL: URL?
  private let smallImageURL: URL?
  private let name: String
  private let rolesRu: [String]
  private let rolesEn: [String]

  #if !os(tvOS)
    private let cornerRadius: CGFloat = 12
  #endif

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
      .aspectRatio(9 / 12, contentMode: .fit)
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

#if os(tvOS)
  extension CharacterCard {
    struct Button: View {
      // MARK: Properties

      private let action: @MainActor @Sendable () -> Void
      private let card: CharacterCard

      // MARK: Lifecycle

      init(
        action: @escaping @MainActor @Sendable () -> Void,
        imageURL: URL?,
        smallImageURL: URL?,
        name: String,
        rolesRu: [String],
        rolesEn: [String],
      ) {
        self.action = action
        self.card = CharacterCard(
          imageURL: imageURL,
          smallImageURL: smallImageURL,
          name: name,
          rolesRu: rolesRu,
          rolesEn: rolesEn,
        )
      }

      // MARK: Content Properties

      var body: some View {
        SwiftUI.Button(action: self.action) {
          self.card
        }
        .buttonStyle(.borderless)
      }
    }
  }
#else
  extension CharacterCard {
    struct Link: View {
      // MARK: Properties

      private let destination: URL
      private let card: CharacterCard

      // MARK: Lifecycle

      init(
        destination: URL,
        imageURL: URL?,
        smallImageURL: URL?,
        name: String,
        rolesRu: [String],
        rolesEn: [String],
      ) {
        self.destination = destination
        self.card = CharacterCard(
          imageURL: imageURL,
          smallImageURL: smallImageURL,
          name: name,
          rolesRu: rolesRu,
          rolesEn: rolesEn,
        )
      }

      // MARK: Content Properties

      var body: some View {
        SwiftUI.Link(destination: self.destination) {
          self.card
        }
        .buttonStyle(.plain)
      }
    }
  }
#endif
