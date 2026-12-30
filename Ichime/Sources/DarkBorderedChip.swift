import SwiftUI

struct DarkBorderedChip<Content: View>: View {
  // MARK: Nested Types

  enum Size {
    case small
    case large
  }

  // MARK: Properties

  let size: Size
  @ViewBuilder let content: Content

  #if os(tvOS)
    private let lineWidth: CGFloat = 4
  #else
    private let lineWidth: CGFloat = 2
  #endif

  // MARK: Computed Properties

  private var font: Font {
    #if os(tvOS)
      switch self.size {
      case .small: .caption2
      case .large: .caption
      }
    #else
      switch self.size {
      case .small: .footnote
      case .large: .subheadline
      }
    #endif
  }

  private var minimumCornerRadius: CGFloat {
    #if os(tvOS)
      switch self.size {
      case .small: 8
      case .large: 16
      }
    #else
      switch self.size {
      case .small: 6
      case .large: 8
      }
    #endif
  }

  private var horizontalPadding: CGFloat {
    #if os(tvOS)
      switch self.size {
      case .small: 8
      case .large: 12
      }
    #else
      switch self.size {
      case .small: 6
      case .large: 8
      }
    #endif
  }

  private var verticalPadding: CGFloat {
    #if os(tvOS)
      switch self.size {
      case .small: 4
      case .large: 8
      }
    #else
      switch self.size {
      case .small: 2
      case .large: 4
      }
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    let shape = ConcentricRectangle(
      corners: .concentric(minimum: .fixed(self.minimumCornerRadius)),
      isUniform: true,
    )

    self.content
      .font(self.font)
      .fontWeight(.semibold)
      .foregroundStyle(.primary)
      .lineLimit(1)
      .padding(.horizontal, self.horizontalPadding)
      .padding(.vertical, self.verticalPadding)
      .background(.regularMaterial, in: shape)
      .overlay {
        shape.stroke(.quaternary, lineWidth: self.lineWidth)
      }
      .clipShape(shape)
      .environment(\.colorScheme, .dark)
  }
}
