import SwiftUI

/// A two-column row that places its content on opposite sides of an active vertical fold.
struct FoldAwareHStack<Leading: View, Trailing: View>: View {
  // MARK: Nested Types

  private struct ColumnLayout: Equatable {
    let trailingWidth: CGFloat
    let spacing: CGFloat
  }

  // MARK: SwiftUI Properties

  @State private var layout: ColumnLayout?

  // MARK: Properties

  private let alignment: VerticalAlignment
  private let spacing: CGFloat
  private let flatTrailingWidth: ((CGFloat) -> CGFloat)?
  private let leading: Leading
  private let trailing: Trailing

  // MARK: Lifecycle

  /// `flatTrailingWidth` receives the full row width and defaults to an even split.
  init(
    alignment: VerticalAlignment = .center,
    spacing: CGFloat = 8,
    flatTrailingWidth: ((CGFloat) -> CGFloat)? = nil,
    @ViewBuilder leading: () -> Leading,
    @ViewBuilder trailing: () -> Trailing,
  ) {
    self.alignment = alignment
    self.spacing = spacing
    self.flatTrailingWidth = flatTrailingWidth
    self.leading = leading()
    self.trailing = trailing()
  }

  // MARK: Content Properties

  var body: some View {
    HStack(alignment: self.alignment, spacing: self.layout?.spacing ?? self.spacing) {
      self.leading
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

      self.trailing
        .frame(width: self.layout?.trailingWidth)
    }
    .frame(minWidth: 0, maxWidth: .infinity)
    .background {
      GeometryReader { geometry in
        Color.clear.onChange(of: self.columnLayout(in: geometry), initial: true) { _, layout in
          self.layout = layout
        }
      }
    }
  }

  // MARK: Functions

  private func columnLayout(in geometry: GeometryProxy) -> ColumnLayout {
    let width = geometry.size.width
    let divisions = geometry.reservedRegions(kind: .division)

    // Measure the hinge in the row's coordinates so asymmetric insets are already accounted for.
    if let fold = divisions.map(\.frame).first(where: {
      $0.height > $0.width && $0.minX > 0 && $0.maxX < width
    }) {
      let trailingWidth = width - fold.maxX
      let extraPadding = max(0, self.spacing - fold.width) / 2
      let padding = min(extraPadding, fold.minX, trailingWidth)
      return ColumnLayout(trailingWidth: trailingWidth - padding, spacing: fold.width + 2 * padding)
    }

    let spacing = min(self.spacing, width)
    let availableWidth = width - spacing
    let preferredWidth = divisions.isEmpty ? self.flatTrailingWidth?(width) : nil
    return ColumnLayout(
      trailingWidth: min(max(0, preferredWidth ?? availableWidth / 2), availableWidth),
      spacing: spacing,
    )
  }
}
