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
    let image: UIImage
    let averageColor: UIColor?
  }

  // MARK: SwiftUI Properties

  @Environment(\.colorScheme) private var colorScheme

  @State private var artwork: Artwork?
  @State private var restingTopInset: CGFloat?
  @State private var scrollDistance: CGFloat = 0

  // MARK: Properties

  let imageURL: URL?
  @ViewBuilder let content: Content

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

  // MARK: Content Properties

  var body: some View {
    GeometryReader { viewport in
      let insets = viewport.safeAreaInsets
      let width = viewport.size.width + insets.leading + insets.trailing
      let artworkHeight = min(width * 1.2, (viewport.size.height + insets.top) * 0.72)
      let blurStart = max(artworkHeight - 220, artworkHeight * 0.48)
      let transitionHeight = min(260, artworkHeight * 0.62)
      let contentPadding = max(0, blurStart - insets.top)

      ZStack(alignment: .top) {
        self.backgroundColor.ignoresSafeArea()

        if let artwork = self.artwork, transitionHeight > 0 {
          GeometryReader { geometry in
            let visibleHeight = contentPadding + insets.top + transitionHeight - self.scrollDistance

            if visibleHeight > 0 {
              self.poster(
                artwork.image,
                width: geometry.size.width,
                height: visibleHeight,
                transitionHeight: transitionHeight,
              )
            }
          }
          .ignoresSafeArea(.container, edges: [.top, .horizontal])
          .allowsHitTesting(false)
          .accessibilityHidden(true)
        }

        ScrollView {
          self.content
            .frame(maxWidth: .infinity)
            .padding(.top, self.imageURL == nil ? 0 : contentPadding)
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
    .task(id: self.imageURL) {
      await self.loadArtwork()
    }
  }

  // MARK: Content Methods

  private func poster(_ image: UIImage, width: CGFloat, height: CGFloat, transitionHeight: CGFloat) -> some View {
    let poster = Image(uiImage: image)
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

  private func loadArtwork() async {
    self.artwork = nil
    guard let imageURL = self.imageURL,
      let (data, response) = try? await URLSession.shared.data(from: imageURL),
      (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? true,
      !Task.isCancelled,
      let image = UIImage(data: data)
    else { return }

    self.artwork = Artwork(image: image, averageColor: self.averageColor(of: image))
  }

  private func averageColor(of image: UIImage) -> UIColor? {
    guard let image = CIImage(image: image) else { return nil }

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
