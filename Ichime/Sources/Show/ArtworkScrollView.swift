import CoreImage.CIFilterBuiltins
import SwiftUI

struct ArtworkScrollView<Content: View>: View {
  // MARK: Nested Types

  private struct Artwork {
    let image: UIImage
    let averageColor: Color?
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

    return if self.colorScheme == .dark {
      Color.black.mix(with: averageColor, by: 0.22, in: .device)
    }
    else {
      Color.white.mix(with: averageColor, by: 0.14, in: .device)
    }
  }

  // MARK: Content Properties

  var body: some View {
    GeometryReader { viewport in
      let insets = viewport.safeAreaInsets
      let width = viewport.size.width + insets.leading + insets.trailing
      let artworkHeight = min(width * 1.2, (viewport.size.height + insets.top) * 0.72)
      let transitionHeight = min(220, artworkHeight * 0.52)
      let contentPadding = max(0, artworkHeight - transitionHeight - insets.top)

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
            stops: [.init(color: .black, location: 0), .init(color: .clear, location: 0.82)],
            startPoint: transitionStart,
            endPoint: .bottom,
          )
        }
      }
      .mask {
        LinearGradient(
          stops: [
            .init(color: .black, location: 0),
            .init(color: .black.opacity(0.8), location: 0.25),
            .init(color: .black.opacity(0.2), location: 0.75),
            .init(color: .clear, location: 1),
          ],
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

  private func averageColor(of image: UIImage) -> Color? {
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
    let alpha = Double(pixel[3])
    return Color(red: Double(pixel[0]) / alpha, green: Double(pixel[1]) / alpha, blue: Double(pixel[2]) / alpha)
  }
}
