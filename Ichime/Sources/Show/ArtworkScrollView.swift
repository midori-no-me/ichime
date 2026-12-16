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

struct ArtworkScrollView<Content: View>: View {
  // MARK: Nested Types

  private struct Artwork {
    let image: Image
    let averageColor: UIColor?
  }

  // MARK: SwiftUI Properties

  @Environment(\.colorScheme) private var colorScheme

  @State private var artwork: Artwork?
  @State private var restingTopInset: CGFloat?
  @State private var scrollDistance: CGFloat = 0

  // MARK: Properties

  let imageURL: URL?
  let showsArtwork: Bool
  let content: Content

  // MARK: Computed Properties

  private var backgroundColor: Color {
    guard let averageColor = self.artwork?.averageColor else {
      return Color(uiColor: .systemBackground)
    }

    var hue: CGFloat = 0
    var saturation: CGFloat = 0
    var brightness: CGFloat = 0
    guard averageColor.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: nil) else {
      return Color(uiColor: .systemBackground)
    }

    if self.colorScheme == .dark {
      return Color(hue: hue, saturation: min(saturation * 1.35, 1), brightness: min(max(brightness * 0.55, 0.19), 0.40))
    }

    return Color(hue: hue, saturation: min(saturation * 0.36, 0.28), brightness: 0.96)
  }

  // MARK: Lifecycle

  init(imageURL: URL?, showsArtwork: Bool = true, @ViewBuilder content: () -> Content) {
    self.imageURL = imageURL
    self.showsArtwork = showsArtwork
    self.content = content()
  }

  // MARK: Content Properties

  var body: some View {
    GeometryReader { viewport in
      let insets = viewport.safeAreaInsets
      let width = viewport.size.width + insets.leading + insets.trailing
      let artworkHeight = min(width * 1.2, (viewport.size.height + insets.top) * 0.72)
      let blurStart = max(artworkHeight - 220, artworkHeight * 0.48, insets.top)
      let transitionHeight = min(260, artworkHeight * 0.62)
      let contentPadding = blurStart + transitionHeight / 2 - insets.top

      ZStack(alignment: .top) {
        self.artworkBackground(height: blurStart + transitionHeight, transitionHeight: transitionHeight)

        ScrollView {
          self.content
            .frame(maxWidth: .infinity)
            .padding(.top, self.showsArtwork && self.imageURL != nil ? contentPadding : 0)
        }
        .scrollBounceBehavior(.always)
        .scrollEdgeEffectStyle(.soft, for: .top)
        .onScrollGeometryChange(for: ScrollGeometry.self, of: { $0 }) { previous, current in
          // The refresh control temporarily changes the top inset. Measure movement from the resting inset.
          let restingTopInset = self.restingTopInset ?? previous.contentInsets.top
          self.restingTopInset = restingTopInset
          self.scrollDistance = current.contentOffset.y + restingTopInset
        }
      }
      .onChange(of: insets.top) {
        self.restingTopInset = nil
      }
    }
  }

  // MARK: Content Methods

  private func artworkBackground(height: CGFloat, transitionHeight: CGFloat) -> some View {
    AsyncImage(url: self.imageURL, transaction: .init(animation: .default)) { phase in
      ZStack(alignment: .top) {
        Color(uiColor: .systemBackground).ignoresSafeArea()

        if let artwork = self.artwork {
          ZStack(alignment: .top) {
            self.backgroundColor.ignoresSafeArea()

            if self.showsArtwork {
              GeometryReader { geometry in
                let visibleHeight = height - self.scrollDistance

                if visibleHeight > 0, transitionHeight > 0 {
                  self.poster(
                    artwork.image,
                    width: geometry.size.width,
                    height: visibleHeight,
                    transitionHeight: transitionHeight,
                  )
                }
              }
              .ignoresSafeArea(.container, edges: [.top, .horizontal])
            }
          }
          .transition(.opacity)
        }
      }
      .animation(.default, value: self.artwork?.image)
      .onChange(of: phase.image, initial: true) { _, image in
        self.artwork = image.map { Artwork(image: $0, averageColor: self.averageColor(of: $0)) }
      }
    }
    .allowsHitTesting(false)
    .accessibilityHidden(true)
  }

  private func poster(_ image: Image, width: CGFloat, height: CGFloat, transitionHeight: CGFloat) -> some View {
    let poster =
      image
      .resizable()
      .scaledToFill()
      .frame(width: width, height: height)
      .clipped()

    // The start can move past the top edge as the artwork scrolls away.
    let transitionStart = UnitPoint(x: 0.5, y: 1 - transitionHeight / height)

    return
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

  // MARK: Functions

  private func averageColor(of image: Image) -> UIColor? {
    let thumbnail = ImageRenderer(content: image.resizable().interpolation(.high).frame(width: 32, height: 32))
    guard let pixels = thumbnail.cgImage else { return nil }

    let image = CIImage(cgImage: pixels)
    let average = CIFilter.areaAverage()
    average.inputImage = image
    average.extent = image.extent
    guard let output = average.outputImage else { return nil }

    var pixel = [UInt8](repeating: 0, count: 4)
    CIContext().render(
      output,
      toBitmap: &pixel,
      rowBytes: pixel.count,
      bounds: output.extent,
      format: .RGBA8,
      colorSpace: CGColorSpace(name: CGColorSpace.sRGB),
    )

    guard pixel[3] != 0 else { return nil }
    let alpha = CGFloat(pixel[3])
    return UIColor(
      red: CGFloat(pixel[0]) / alpha,
      green: CGFloat(pixel[1]) / alpha,
      blue: CGFloat(pixel[2]) / alpha,
      alpha: 1
    )
  }
}
