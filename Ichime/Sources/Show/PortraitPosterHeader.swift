import SwiftUI

struct PortraitPosterHeader<Overlay: View, Below: View>: View {
  // MARK: SwiftUI Properties

  @State private var scrollOffset: CGFloat = 0

  // MARK: Properties

  let imageURL: URL?
  @ViewBuilder let overlay: Overlay
  @ViewBuilder let below: Below

  // MARK: Content Properties

  var body: some View {
    GeometryReader { container in
      let topInset = container.safeAreaInsets.top

      ScrollView(.vertical) {
        VStack {
          self.overlay
            .frame(maxWidth: .infinity)
            .anchorPreference(key: PosterBounds.self, value: .bounds) { $0 }

          self.below
        }
        .frame(maxWidth: .infinity)
      }
      .onScrollGeometryChange(for: CGFloat?.self) { geometry in
        // SwiftUI can report zero insets before the scroll view applies the safe area.
        guard topInset == 0 || geometry.contentInsets.top > 0 || geometry.contentOffset.y != 0 else { return nil }
        // The toolbar is the resting origin. The refresh inset is transient.
        return geometry.contentOffset.y + topInset
      } action: { _, offset in
        if let offset {
          self.scrollOffset = offset
        }
      }
      .backgroundPreferenceValue(PosterBounds.self) { bounds in
        // Draw behind the scroll view so refresh can reveal the poster above the header.
        GeometryReader { viewport in
          AsyncImage(url: self.imageURL) { phase in
            if let image = phase.image, let bounds {
              let top = min(0, -self.scrollOffset)
              let bottom = topInset + viewport[bounds].height - self.scrollOffset

              if bottom > 0 {
                image
                  .resizable()
                  .scaledToFill()
                  .frame(width: viewport.size.width, height: bottom - top)
                  .clipped()
                  .offset(y: top)
              }
            }
          }
        }
        .transaction { $0.animation = nil }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
        .ignoresSafeArea(.container, edges: [.top, .horizontal])
      }
    }
  }
}

private struct PosterBounds: PreferenceKey {
  static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
    value = value ?? nextValue()
  }
}

#Preview {
  NavigationStack {
    PortraitPosterHeader(imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")) {
      VStack(alignment: .leading) {
        Text("Fool Night")
          .font(.title)
          .fontWeight(.semibold)

        Text("ONA · 2026")
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .safeAreaPadding(.horizontal)
      .padding(.bottom)
      .foregroundStyle(.white)
    } below: {
      ForEach(0..<100) { i in
        Text(String(i))
      }
    }
    .refreshable { try? await Task.sleep(for: .seconds(1)) }
    .toolbar {
      Button("Share", systemImage: "square.and.arrow.up") {}
    }
  }
}
