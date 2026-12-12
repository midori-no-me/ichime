import SwiftUI

struct PortraitPosterHeader<Overlay: View>: View {
  // MARK: Properties

  let imageURL: URL?
  @ViewBuilder let overlay: Overlay

  // MARK: Content Properties

  var body: some View {
    self.overlay
      .frame(maxWidth: .infinity)
      .background {
        GeometryReader { geometry in
          let contentSpace = NamedCoordinateSpace.named(PortraitPosterCoordinateSpace.scrollContent)
          if geometry.bounds(of: contentSpace) != nil, geometry.frame(in: contentSpace).minY == 0 {
            Color.clear
              .anchorPreference(key: PortraitPosterPreference.self, value: .bounds) {
                .init(imageURL: self.imageURL, bounds: $0)
              }
          }
          else {
            PortraitPosterArtwork(imageURL: self.imageURL)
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
        GeometryReader { geometry in
          let bounds = geometry[poster.bounds]
          // Refresh temporarily changes the top inset. The raw offset still
          // tracks the actual content edge throughout the release animation.
          let height = max(0, (self.contentTop ?? bounds.minY) + bounds.height)

          PortraitPosterArtwork(imageURL: poster.imageURL)
            .frame(width: geometry.size.width, height: height)
        }
        .ignoresSafeArea(.container, edges: [.top, .horizontal])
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

private struct PortraitPosterPreference: PreferenceKey {
  // MARK: Nested Types

  struct Poster {
    let imageURL: URL?
    let bounds: Anchor<CGRect>
  }

  // MARK: Static Computed Properties

  static var defaultValue: Poster? { nil }

  // MARK: Static Functions

  static func reduce(value: inout Poster?, nextValue: () -> Poster?) {
    value = value ?? nextValue()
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
