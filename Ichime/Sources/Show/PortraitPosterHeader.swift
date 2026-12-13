import SwiftUI

struct PortraitPosterHeader<Overlay: View>: View {
  // MARK: Properties

  let imageURL: URL?
  @ViewBuilder let overlay: Overlay

  // MARK: Content Properties

  var body: some View {
    self.overlay
      .frame(maxWidth: .infinity)
      .backgroundPreferenceValue(PortraitPosterShadeStartPreference.self) { shadeStart in
        GeometryReader { geometry in
          let contentSpace = NamedCoordinateSpace.named(PortraitPosterCoordinateSpace.scrollContent)
          if geometry.bounds(of: contentSpace) != nil, geometry.frame(in: contentSpace).minY == 0 {
            Color.clear
              .anchorPreference(key: PortraitPosterPreference.self, value: .bounds) {
                .init(imageURL: self.imageURL, bounds: $0, shadeStart: shadeStart)
              }
          }
          else {
            PortraitPosterArtwork(imageURL: self.imageURL)
              .overlay {
                if let shadeStart {
                  GeometryReader { artwork in
                    PortraitPosterShade(fadeEnd: artwork[shadeStart].y, height: artwork.size.height)
                  }
                }
              }
              .ignoresSafeArea(.container, edges: [.top, .horizontal])
          }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
      }
  }
}

/// A vertical scroll view that extends a leading portrait poster behind the native refresh control.
struct PortraitPosterScrollView<Content: View>: View {
  // MARK: SwiftUI Properties

  @State private var contentTop: CGFloat?

  // MARK: Properties

  @ViewBuilder let content: Content

  // MARK: Content Properties

  var body: some View {
    ScrollView {
      VStack {
        self.content
      }
      .coordinateSpace(.named(PortraitPosterCoordinateSpace.scrollContent))
    }
    .onScrollGeometryChange(for: CGFloat.self, of: { -$0.contentOffset.y }) { _, contentTop in
      self.contentTop = contentTop
    }
    .backgroundPreferenceValue(PortraitPosterPreference.self) { poster in
      if let poster {
        GeometryReader { safeArea in
          GeometryReader { geometry in
            let bounds = geometry[poster.bounds]
            let topInset = safeArea.frame(in: .global).minY - geometry.frame(in: .global).minY
            let restingHeight = bounds.height + max(0, topInset)
            // The raw offset tracks the visible edge even when refresh changes the scroll inset.
            let visibleHeight = max(0, (self.contentTop ?? bounds.minY) + bounds.height)
            let artworkHeight = max(restingHeight, visibleHeight)

            // Move the artwork with the header's bottom edge and grow it during overscroll.
            PortraitPosterArtwork(imageURL: poster.imageURL)
              .frame(width: geometry.size.width, height: artworkHeight)
              .overlay {
                if let shadeStart = poster.shadeStart {
                  // Shade the full artwork so the fade is cropped along with the poster.
                  let distanceFromBottom = bounds.maxY - geometry[shadeStart].y
                  PortraitPosterShade(fadeEnd: artworkHeight - distanceFromBottom, height: artworkHeight)
                }
              }
              .frame(height: visibleHeight, alignment: .bottom)
              .clipped()
          }
          .ignoresSafeArea(.container, edges: [.top, .horizontal])
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
      }
    }
    .transformPreference(PortraitPosterPreference.self) { $0 = nil }
  }
}

private enum PortraitPosterCoordinateSpace {
  case scrollContent
}

extension View {
  func portraitPosterShadeStart() -> some View {
    self.anchorPreference(key: PortraitPosterShadeStartPreference.self, value: .top) { $0 }
  }
}

private struct PortraitPosterShadeStartPreference: PreferenceKey {
  static var defaultValue: Anchor<CGPoint>? { nil }

  static func reduce(value: inout Anchor<CGPoint>?, nextValue: () -> Anchor<CGPoint>?) {
    value = value ?? nextValue()
  }
}

private struct PortraitPosterPreference: PreferenceKey {
  // MARK: Nested Types

  struct Poster {
    let imageURL: URL?
    let bounds: Anchor<CGRect>
    let shadeStart: Anchor<CGPoint>?
  }

  // MARK: Static Computed Properties

  static var defaultValue: Poster? { nil }

  // MARK: Static Functions

  static func reduce(value: inout Poster?, nextValue: () -> Poster?) {
    value = value ?? nextValue()
  }
}

private struct PortraitPosterShade: View {
  let fadeEnd: CGFloat
  let height: CGFloat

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

private struct PortraitPosterArtwork: View {
  // MARK: Properties

  let imageURL: URL?

  // MARK: Content Properties

  var body: some View {
    Color(white: 0.35)
      .overlay {
        AsyncImage(url: self.imageURL) { phase in
          phase.image?
            .resizable()
            .scaledToFill()
        }
      }
      .clipped()
  }
}

#Preview {
  let detail = NavigationStack {
    PortraitPosterScrollView {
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
      }

      ForEach(0..<100) { i in
        Text(String(i))
          .safeAreaPadding(.horizontal)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .refreshable { try? await Task.sleep(for: .seconds(3)) }
    .toolbar {
      Button("Share", systemImage: "square.and.arrow.up") {}
    }
  }

  TabView {
    Tab("Home", systemImage: "house") {
      detail
    }

    Tab("Search", systemImage: "magnifyingglass", role: .search) {
      Text("Search")
    }
  }
}
