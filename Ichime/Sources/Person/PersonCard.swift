import IchimeUtils
import SwiftUI

struct PersonCard: View {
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

  // MARK: Content Properties

  var body: some View {
    #if os(tvOS)
      self.portrait
      self.caption
    #else
      VStack {
        self.portrait
        self.caption
      }
      .contentShape(Rectangle())
    #endif
  }

  private var portrait: some View {
    Circle()
      .fill(.quaternary)
      .aspectRatio(1, contentMode: .fit)
      .fixedSize(horizontal: false, vertical: true)
      .overlay {
        NetworkAwareAsyncImage(
          url: self.imageURL,
          reducedQualityURL: self.smallImageURL,
          transaction: .init(animation: .default),
        ) { phase in
          if let image = phase.image {
            GeometryReader { portrait in
              image.resizable()
                .scaledToFill()
                .frame(width: portrait.size.width, height: portrait.size.height, alignment: .top)
            }
          }
          else {
            Text(verbatim: initials(from: self.name))
              .font(.title2.weight(.medium))
              .fontDesign(.rounded)
              .lineLimit(1)
              .minimumScaleFactor(0.25)
              .padding()
              #if os(tvOS)
                .foregroundStyle(self.isFocused ? .primary : .secondary)
              #else
                .foregroundStyle(.secondary)
              #endif
          }
        }
      }
      .clipShape(Circle())
      #if os(tvOS)
        .hoverEffect(.highlight)
      #else
        .overlay {
          Circle()
          .strokeBorder(.quinary, lineWidth: 1)
        }
      #endif
      .accessibilityHidden(true)
  }

  private var caption: some View {
    ShowCreditCardCaption(name: self.name, rolesRu: self.rolesRu, rolesEn: self.rolesEn, roleLineLimit: 2)
  }
}

#if os(tvOS)
  extension PersonCard {
    struct Button: View {
      // MARK: Properties

      private let action: @MainActor @Sendable () -> Void
      private let card: PersonCard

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
        self.card = PersonCard(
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
        .buttonBorderShape(.circle)
      }
    }
  }
#else
  extension PersonCard {
    struct Link: View {
      // MARK: Properties

      private let destination: URL
      private let card: PersonCard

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
        self.card = PersonCard(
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
