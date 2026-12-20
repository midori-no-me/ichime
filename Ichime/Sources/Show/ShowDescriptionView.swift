import IchimeShow
import SwiftUI

struct ShowDescriptionView: View {
  // MARK: Nested Types

  struct Presentation: Identifiable {
    let id = UUID()
    let description: ShowDescription
  }

  // MARK: SwiftUI Properties

  #if os(tvOS)
    @State private var scrollPosition = ScrollPosition()
    @State private var scrollGeometry: ScrollGeometry?
  #else
    @Environment(\.dismiss) private var dismiss
  #endif

  // MARK: Properties

  let description: ShowDescription

  // MARK: Content Properties

  var body: some View {
    NavigationStack {
      #if os(tvOS)
        self.descriptionScrollView
          .font(.title3)
          .scrollPosition(self.$scrollPosition)
          .onScrollGeometryChange(for: ScrollGeometry.self, of: { $0 }) { _, geometry in
            self.scrollGeometry = geometry
          }
          .focusable()
          .onMoveCommand { direction in
            self.scroll(in: direction)
          }
          .frame(maxWidth: 1120)
          .frame(maxWidth: .infinity)
          .presentationBackground(.thickMaterial)
      #else
        self.descriptionScrollView
          .navigationTitle(Text(verbatim: self.description.source))
          .navigationBarTitleDisplayMode(.inline)
          .toolbar {
            ToolbarItem(placement: .cancellationAction) {
              Button(role: .close) {
                self.dismiss()
              }
            }
          }
      #endif
    }
  }

  private var descriptionScrollView: some View {
    ScrollView(.vertical) {
      Text(verbatim: self.description.paragraphText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .horizontalSafeAreaPadding()
        #if !os(tvOS)
          .safeAreaPadding(.bottom)
        #endif
    }
  }

  // MARK: Functions

  #if os(tvOS)
    private func scroll(in direction: MoveCommandDirection) {
      guard let geometry = self.scrollGeometry else { return }

      let step = geometry.containerSize.height * 0.75
      let distance: CGFloat
      switch direction {
      case .up: distance = -step
      case .down: distance = step
      default: return
      }

      let maximumOffset = max(0, geometry.contentSize.height - geometry.containerSize.height)
      let offset = min(max(geometry.contentOffset.y + distance, 0), maximumOffset)
      withAnimation {
        self.scrollPosition.scrollTo(y: offset)
      }
    }
  #endif
}
