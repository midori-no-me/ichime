import SwiftUI

struct ArtworkShade: View {
  var body: some View {
    LinearGradient(
      stops: [
        .init(color: .black.opacity(0), location: 0.50),
        .init(color: .black.opacity(0.03), location: 0.55),
        .init(color: .black.opacity(0.14), location: 0.60),
        .init(color: .black.opacity(0.39), location: 0.70),
        .init(color: .black.opacity(0.48), location: 0.75),
        .init(color: .black.opacity(0.65), location: 0.85),
        .init(color: .black.opacity(0.75), location: 1),
      ],
      startPoint: .top,
      endPoint: .bottom,
    )
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }
}
