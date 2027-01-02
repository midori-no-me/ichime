import SwiftUI

struct ScreenshotCard: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  private let imageURL: URL
  private let previewURL: URL?

  #if os(tvOS)
    // Match the borderless button's image corner radius.
    private let cornerRadius: CGFloat = 24
  #else
    private let cornerRadius: CGFloat = 12
  #endif

  // MARK: Content Properties

  var body: some View {
    Color.black
      .aspectRatio(16 / 9, contentMode: .fit)
      .overlay {
        NetworkAwareAsyncImage(
          url: self.imageURL,
          reducedQualityURL: self.previewURL,
          transaction: .init(animation: .default),
        ) { phase in
          if let image = phase.image {
            image.resizable()
              .scaledToFit()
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
          else if phase.image == nil {
            Image(systemName: "photo")
              .font(.title2)
              #if os(tvOS)
                .foregroundStyle(self.isFocused ? .primary : .secondary)
              #else
                .foregroundStyle(.secondary)
              #endif
          }
          else {
            EmptyView()
          }
        }
        .colorScheme(.dark)
      }
      .hoverEffect(.highlight)
      .accessibilityElement(children: .ignore)
      #if !os(tvOS)
        .overlay {
          RoundedRectangle(cornerRadius: self.cornerRadius, style: .circular)
          .strokeBorder(.quinary, lineWidth: 1)
        }
        .clipShape(.rect(cornerRadius: self.cornerRadius, style: .circular))
      #endif
  }
}

extension ScreenshotCard {
  struct Button: View {
    // MARK: Properties

    private let action: @MainActor @Sendable () -> Void
    private let card: ScreenshotCard
    private let accessibilityLabel: Text

    // MARK: Lifecycle

    init(
      action: @escaping @MainActor @Sendable () -> Void,
      imageURL: URL,
      previewURL: URL?,
      accessibilityLabel: Text,
    ) {
      self.action = action
      self.card = ScreenshotCard(imageURL: imageURL, previewURL: previewURL)
      self.accessibilityLabel = accessibilityLabel
    }

    // MARK: Content Properties

    var body: some View {
      SwiftUI.Button(action: self.action) {
        self.card
          .accessibilityLabel(self.accessibilityLabel)
      }
    }
  }
}
