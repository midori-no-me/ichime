import SwiftUI

struct PortraitPosterHeader<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.usesPortraitPosterScrollBackground) private var usesScrollBackground

  // MARK: Properties

  let posterURL: URL?
  @ViewBuilder let content: Content

  // MARK: Content Properties

  var body: some View {
    self.content
      .frame(maxWidth: .infinity)
      .background {
        if let posterURL = self.posterURL {
          AsyncImage(url: posterURL) { phase in
            if let image = phase.image {
              if self.usesScrollBackground {
                Color.clear.anchorPreference(key: PortraitPosterPreference.self, value: .bounds) {
                  PortraitPosterPreference.Placement(image: image, bounds: $0)
                }
              }
              else {
                GeometryReader { geometry in
                  PortraitPosterArtwork(image: image, size: geometry.size)
                }
              }
            }
          }
          .accessibilityHidden(true)
          .allowsHitTesting(false)
        }
      }
  }
}

private struct PortraitPosterArtwork: View {
  // MARK: Properties

  let image: Image
  let size: CGSize

  // MARK: Content Properties

  var body: some View {
    self.image
      .resizable()
      .scaledToFill()
      .frame(width: self.size.width, height: self.size.height)
      .clipped()
  }
}

private struct PortraitPosterPreference: PreferenceKey {
  // MARK: Nested Types

  struct Placement {
    let image: Image
    let bounds: Anchor<CGRect>
  }

  // MARK: Static Computed Properties

  static var defaultValue: Placement? { nil }

  // MARK: Static Functions

  static func reduce(value: inout Placement?, nextValue: () -> Placement?) {
    value = value ?? nextValue()
  }
}

extension EnvironmentValues {
  @Entry fileprivate var usesPortraitPosterScrollBackground = false
}

private struct PortraitPosterScrollModifier: ViewModifier {
  // MARK: SwiftUI Properties

  @State private var scrollOffset: CGFloat = 0

  // MARK: Content Methods

  func body(content: Content) -> some View {
    GeometryReader { container in
      let topInset = container.safeAreaInsets.top

      content
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
          // Include the safe area in the resting offset while preserving the refresh displacement.
          geometry.contentOffset.y + min(geometry.contentInsets.top, topInset)
        } action: { _, offset in
          self.scrollOffset = offset
        }
        .environment(\.usesPortraitPosterScrollBackground, true)
        .backgroundPreferenceValue(PortraitPosterPreference.self) { poster in
          // Draw behind the scroll view so refresh can reveal the poster above the header.
          GeometryReader { viewport in
            if let poster {
              let headerHeight = viewport[poster.bounds].height
              let top = min(0, -self.scrollOffset)
              let bottom = topInset + headerHeight - self.scrollOffset

              if bottom > 0 {
                PortraitPosterArtwork(
                  image: poster.image,
                  size: CGSize(width: viewport.size.width, height: bottom - top),
                )
                .offset(y: top)
              }
            }
          }
          .accessibilityHidden(true)
          .allowsHitTesting(false)
          .ignoresSafeArea(.container, edges: [.top, .horizontal])
        }
    }
  }
}

extension ScrollView {
  /// Extends a top poster header behind the toolbar and stretches it during pull-down.
  @MainActor
  func stretchyPortraitPosterHeader() -> some View {
    self.modifier(PortraitPosterScrollModifier())
  }
}

#Preview {
  NavigationStack {
    ScrollView(.vertical) {
      VStack {
        PortraitPosterHeader(posterURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")) {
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
        }

        ForEach(0..<100) { i in
          Text(String(i))
        }
      }
      .frame(maxWidth: .infinity)
    }
    .stretchyPortraitPosterHeader()
    .refreshable { try? await Task.sleep(for: .seconds(1)) }
    .toolbar {
      Button("Share", systemImage: "square.and.arrow.up") {}
    }
  }
}
