import SwiftUI

struct PortraitPosterHeader<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.portraitPosterScrollGeometry) private var scrollGeometry
  @Environment(\.portraitPosterTopInset) private var topInset

  // MARK: Properties

  let posterURL: URL?
  @ViewBuilder let content: Content

  // MARK: Content Properties

  var body: some View {
    self.content
      .padding(.top, self.topInset)
      .frame(maxWidth: .infinity)
      .background {
        if let posterURL = self.posterURL {
          GeometryReader { geometry in
            let stretch = self.scrollGeometry?.stretch ?? 0

            AsyncImage(url: posterURL) { phase in
              if let image = phase.image {
                image
                  .resizable()
                  .scaledToFill()
                  .frame(width: geometry.size.width, height: geometry.size.height + stretch)
                  .clipped()
                  .backgroundExtensionEffect()
              }
            }
            // Keep the top of the poster at the scroll edge during pull-down.
            .offset(y: -stretch)
          }
          .accessibilityHidden(true)
          .allowsHitTesting(false)
        }
      }
  }
}

@Observable
private final class PortraitPosterScrollGeometry {
  var stretch: CGFloat = 0
}

extension EnvironmentValues {
  @Entry fileprivate var portraitPosterScrollGeometry: PortraitPosterScrollGeometry?
  @Entry fileprivate var portraitPosterTopInset: CGFloat = 0
}

private struct PortraitPosterScrollModifier: ViewModifier {
  // MARK: SwiftUI Properties

  @State private var geometry = PortraitPosterScrollGeometry()

  // MARK: Content Methods

  func body(content: Content) -> some View {
    GeometryReader { container in
      content
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
          max(0, -(geometry.contentOffset.y + geometry.contentInsets.top))
        } action: { _, stretch in
          self.geometry.stretch = stretch
        }
        .environment(\.portraitPosterScrollGeometry, self.geometry)
        .environment(\.portraitPosterTopInset, container.safeAreaInsets.top)
        .ignoresSafeArea(.container, edges: .top)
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
//          VStack(alignment: .leading) {
//            Text("Fool Night")
//              .font(.title)
//              .fontWeight(.semibold)
//
//            Text("ONA · 2026")
//          }
//          .padding()
//          .frame(maxWidth: .infinity, alignment: .leading)
//          .safeAreaPadding(.horizontal)
//          .padding(.bottom)
//          .foregroundStyle(.white)
          Color.red
        }

        ForEach(0..<100) { i in
          Text(String(i))
        }
      }
      .frame(maxWidth: .infinity)
    }
    .stretchyPortraitPosterHeader()
    .refreshable {}
    .navigationTitle("Show Details")
    .navigationBarTitleDisplayMode(.large)
  }
}
