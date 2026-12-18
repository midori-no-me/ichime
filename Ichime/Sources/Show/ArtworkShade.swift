import SwiftUI

extension View {
  func artworkShadeStart() -> some View {
    self.anchorPreference(key: ArtworkShadeStartPreference.self, value: .top) { $0 }
  }

  func artworkShadeBackground() -> some View {
    self.backgroundPreferenceValue(ArtworkShadeStartPreference.self) { shadeStart in
      if let shadeStart {
        GeometryReader { artwork in
          ArtworkShade(fadeEnd: artwork[shadeStart].y, height: artwork.size.height)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
      }
    }
    .transformPreference(ArtworkShadeStartPreference.self) { $0 = nil }
  }
}

struct ArtworkShadeStartPreference: PreferenceKey {
  // MARK: Static Computed Properties

  static var defaultValue: Anchor<CGPoint>? { nil }

  // MARK: Static Functions

  static func reduce(value: inout Anchor<CGPoint>?, nextValue: () -> Anchor<CGPoint>?) {
    value = value ?? nextValue()
  }
}

struct ArtworkShade: View {
  // MARK: Properties

  let fadeEnd: CGFloat
  let height: CGFloat

  // MARK: Content Properties

  var body: some View {
    let shade = Color.black.opacity(0.6)

    if self.fadeEnd > 0, self.height > 0 {
      LinearGradient(
        stops: [
          .init(color: .black.opacity(0), location: 0),
          .init(color: shade, location: min(self.fadeEnd / self.height, 1)),
          .init(color: shade, location: 1),
        ],
        startPoint: .top,
        endPoint: .bottom,
      )
    }
    else {
      shade
    }
  }
}
