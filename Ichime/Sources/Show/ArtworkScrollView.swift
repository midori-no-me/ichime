import CoreImage.CIFilterBuiltins
import SwiftUI

private enum ArtworkFade {
  // MARK: Static Properties

  static let detail = Self.gradient(endingAt: 0.82)
  static let background = Self.gradient(endingAt: 1)

  // MARK: Static Functions

  private static func gradient(endingAt end: CGFloat) -> Gradient {
    Gradient(
      stops: (0...16).map { step in
        let progress = CGFloat(step) / 16
        let opacity = 1 - progress * progress * (3 - 2 * progress)
        return .init(color: .black.opacity(opacity), location: progress * end)
      }
    )
  }
}

private struct ArtworkBackdrop: View {
  // MARK: Nested Types

  private struct RenderRequest: Equatable {
    let image: Image
    let size: CGSize
  }

  // MARK: Static Properties

  private static let imageContext = CIContext()

  // MARK: SwiftUI Properties

  @State private var blurredImage: Image?

  // MARK: Properties

  let image: Image
  let frameSize: CGSize
  let height: CGFloat

  // MARK: Content Properties

  var body: some View {
    let request = RenderRequest(image: self.image, size: self.frameSize)

    GeometryReader { _ in
      if let blurredImage = self.blurredImage {
        let backdrop = blurredImage.resizable().frame(width: self.frameSize.width, height: self.frameSize.height)

        // Mirror each edge into its bounce area without changing the main image's scale.
        VStack(spacing: 0) {
          backdrop.scaleEffect(x: 1, y: -1)
          backdrop
          backdrop.scaleEffect(x: 1, y: -1)
        }
        .scaleEffect(x: 1, y: self.height / self.frameSize.height, anchor: .top)
        .offset(y: -self.height)
        .opacity(0.5)
      }
    }
    .task(id: request) {
      self.blurredImage = self.renderBlurredImage(request)
    }
  }

  // MARK: Functions

  private func renderBlurredImage(_ request: RenderRequest) -> Image? {
    guard request.size.width > 0 else { return nil }

    let renderer = ImageRenderer(
      content: request.image.resizable().frame(width: request.size.width, height: request.size.height)
    )
    renderer.scale = 0.25
    guard let pixels = renderer.cgImage else { return nil }

    let source = CIImage(cgImage: pixels)
    let filter = CIFilter.gaussianBlur()
    filter.inputImage = source.clampedToExtent()
    filter.radius = 100 * Float(renderer.scale)
    guard let output = filter.outputImage,
      let blurred = Self.imageContext.createCGImage(output, from: source.extent)
    else { return nil }

    return Image(decorative: blurred, scale: renderer.scale)
  }
}

struct ArtworkScrollView<Content: View, Footer: View>: View {
  // MARK: SwiftUI Properties

  @State private var contentHeight: CGFloat = 0
  @State private var restingTopInset: CGFloat?
  @State private var scrollDistance: CGFloat = 0

  // MARK: Properties

  let posterURL: URL?
  let backgroundURL: URL?
  let showsArtwork: Bool
  let content: Content

  private let footer: Footer?
  private let footerSpacing: CGFloat

  private let artworkAspectRatio: CGFloat = 0.7123
  private let artworkOverlayHeight: CGFloat = 240

  // MARK: Lifecycle

  init(posterURL: URL?, backgroundURL: URL?, showsArtwork: Bool = true, @ViewBuilder content: () -> Content)
  where Footer == EmptyView {
    self.init(
      posterURL: posterURL,
      backgroundURL: backgroundURL,
      showsArtwork: showsArtwork,
      content: content(),
      footer: nil,
      footerSpacing: 0,
    )
  }

  init(
    posterURL: URL?,
    backgroundURL: URL?,
    showsArtwork: Bool = true,
    spacing: CGFloat,
    @ViewBuilder content: () -> Content,
    @ViewBuilder footer: () -> Footer,
  ) {
    self.init(
      posterURL: posterURL,
      backgroundURL: backgroundURL,
      showsArtwork: showsArtwork,
      content: content(),
      footer: footer(),
      footerSpacing: spacing,
    )
  }

  private init(
    posterURL: URL?,
    backgroundURL: URL?,
    showsArtwork: Bool,
    content: Content,
    footer: Footer?,
    footerSpacing: CGFloat,
  ) {
    self.posterURL = posterURL
    self.backgroundURL = backgroundURL ?? posterURL
    self.showsArtwork = showsArtwork
    self.content = content
    self.footer = footer
    self.footerSpacing = footerSpacing
  }

  // MARK: Content Properties

  var body: some View {
    GeometryReader { viewport in
      let insets = viewport.safeAreaInsets
      let width = viewport.size.width + insets.leading + insets.trailing
      let artworkHeight = width / self.artworkAspectRatio
      let transitionHeight = min(self.artworkOverlayHeight, max(0, artworkHeight - insets.top))
      let contentPadding = max(0, artworkHeight - transitionHeight - insets.top)

      ScrollView {
        self.scrollContent(insets: insets)
          .frame(maxWidth: .infinity)
          .padding(.top, self.showsArtwork && self.posterURL != nil ? contentPadding : 0)
          .frame(minHeight: viewport.size.height, alignment: .top)
      }
      .background {
        // Keep artwork behind the scroll view so it cannot cover the system refresh control.
        self.artworkBackground(
          viewportHeight: viewport.size.height,
          insets: insets,
          transitionHeight: transitionHeight,
        )
      }
      .scrollBounceBehavior(.always)
      .scrollEdgeEffectStyle(.soft, for: .top)
      .onScrollGeometryChange(for: ScrollGeometry.self, of: { $0 }) { previous, current in
        let previousRestingInset = self.restingTopInset ?? current.contentInsets.top
        let wasOverscrolling = previous.contentOffset.y < -previousRestingInset
        let isOverscrolling = current.contentOffset.y < -current.contentInsets.top

        // Adopt layout insets at rest and keep the reference fixed through refresh.
        let restingTopInset = wasOverscrolling || isOverscrolling ? previousRestingInset : current.contentInsets.top
        self.restingTopInset = restingTopInset
        self.scrollDistance = current.contentOffset.y + restingTopInset
        self.contentHeight = current.contentSize.height
      }
      .ignoresSafeArea(.container, edges: self.footer == nil ? [] : [.horizontal, .bottom])
    }
  }

  // MARK: Content Methods

  @ViewBuilder
  private func scrollContent(insets: EdgeInsets) -> some View {
    if let footer = self.footer {
      let horizontalInsets = EdgeInsets(top: 0, leading: insets.leading, bottom: 0, trailing: insets.trailing)

      VStack(spacing: self.footerSpacing) {
        self.content.safeAreaPadding(horizontalInsets)

        footer
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.vertical, self.footerSpacing)
          .safeAreaPadding(horizontalInsets)
          .safeAreaPadding(.bottom, insets.bottom)
          .background(.thinMaterial, ignoresSafeAreaEdges: [])
      }
    }
    else {
      self.content
    }
  }

  private func artworkBackground(viewportHeight: CGFloat, insets: EdgeInsets, transitionHeight: CGFloat) -> some View {
    AsyncImage(url: self.backgroundURL, transaction: .init(animation: .default)) { backgroundPhase in
      GeometryReader { geometry in
        let safeAreaHeight = insets.top + insets.bottom
        let height = max(self.contentHeight, viewportHeight) + safeAreaHeight
        let blurHeight = max(1, min(height, viewportHeight + safeAreaHeight))
        let visiblePosterHeight = geometry.size.width / self.artworkAspectRatio - self.scrollDistance
        let sharesImage = self.posterURL == self.backgroundURL

        ZStack(alignment: .topLeading) {
          if let image = backgroundPhase.image {
            ArtworkBackdrop(
              image: image,
              frameSize: CGSize(width: geometry.size.width, height: blurHeight),
              height: height,
            )
            .offset(y: -self.scrollDistance)
            .transition(.opacity)
          }

          if self.showsArtwork, self.posterURL != nil {
            AsyncImage(url: sharesImage ? nil : self.posterURL, transaction: .init(animation: .default)) {
              posterPhase in
              let image = sharesImage ? backgroundPhase.image : posterPhase.image
              if let image, visiblePosterHeight > 0 {
                self.poster(
                  image,
                  width: geometry.size.width,
                  height: visiblePosterHeight,
                  transitionHeight: transitionHeight,
                )
                .transition(.opacity)
              }
            }
          }
        }
        .offset(y: -insets.top)
      }
      .ignoresSafeArea(.container, edges: .horizontal)
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  @ViewBuilder
  private func poster(_ image: Image, width: CGFloat, height: CGFloat, transitionHeight: CGFloat) -> some View {
    // Fill the moving viewport with a poster that keeps its proportions during overscroll.
    let posterWidth = width + max(0, -self.scrollDistance) * self.artworkAspectRatio
    let poster =
      image
      .resizable()
      .scaledToFill()
      .frame(width: posterWidth, height: posterWidth / self.artworkAspectRatio)
      .clipped()
      .frame(width: width, height: height)
      .clipped()

    if transitionHeight > 0 {
      // The start can move past the top edge as the artwork scrolls away.
      let transitionStart = UnitPoint(x: 0.5, y: 1 - transitionHeight / height)
      poster
        .blur(radius: 24, opaque: true)
        .overlay {
          poster.mask {
            LinearGradient(
              gradient: ArtworkFade.detail,
              startPoint: transitionStart,
              endPoint: .bottom,
            )
          }
        }
        .mask {
          LinearGradient(
            gradient: ArtworkFade.background,
            startPoint: transitionStart,
            endPoint: .bottom,
          )
        }
    }
    else {
      poster
    }
  }
}
