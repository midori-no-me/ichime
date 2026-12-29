import SwiftUI

struct ShowTableRow<MetadataItems: View>: View {
  // MARK: Properties

  let imageURL: URL?
  let smallImageURL: URL?
  let primaryTitle: String
  let secondaryTitle: String?
  @ViewBuilder let metadataItems: () -> MetadataItems

  #if os(tvOS)
    private let primaryTitleFont: Font = .callout
    private let secondaryTitleFont: Font = .caption
    private let metadataFont: Font = .caption
    private let artworkAndTextSpacing: CGFloat = 24
    private let titlesSpacing: CGFloat = 4
    private let metadataSpacing: CGFloat = 8
  #else
    private let primaryTitleFont: Font = .body
    private let secondaryTitleFont: Font = .footnote
    private let metadataFont: Font = .footnote
    private let artworkAndTextSpacing: CGFloat = 12
    private let titlesSpacing: CGFloat = 2
    private let metadataSpacing: CGFloat = 6

  #endif

  // MARK: Content Properties

  var body: some View {
    HStack(spacing: self.artworkAndTextSpacing) {
      ShowTableRowArtwork(imageURL: self.imageURL, smallImageURL: self.smallImageURL)

      VStack(alignment: .leading, spacing: self.metadataSpacing) {
        VStack(alignment: .leading, spacing: self.titlesSpacing) {
          Text(verbatim: self.primaryTitle)
            .font(self.primaryTitleFont)
            .lineLimit(1)

          if let secondaryTitle = self.secondaryTitle {
            Text(verbatim: secondaryTitle)
              .font(self.secondaryTitleFont)
              .foregroundStyle(.secondary)
              .lineLimit(1)
          }
        }

        Group(subviews: self.metadataItems()) { items in
          if let first = items.first {
            ViewThatFits(in: .horizontal) {
              ForEach(Array((1...items.count).reversed()), id: \.self) { count in
                HStack(spacing: 6) {
                  ForEach(items.prefix(count)) { item in
                    if item.id != first.id {
                      Text(verbatim: "•")
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    }

                    item
                  }
                }
                .fixedSize(horizontal: true, vertical: false)
              }

              first
            }
            .font(self.metadataFont)
            .lineLimit(1)
          }
        }
      }
    }
  }
}

private struct ShowTableRowArtwork: View {
  // MARK: SwiftUI Properties

  #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  #endif

  // MARK: Properties

  let imageURL: URL?
  let smallImageURL: URL?

  private let posterAspectRatio: CGFloat = 0.7123
  private let outline = RoundedRectangle(cornerRadius: 6)

  #if os(tvOS)
    private let posterWidth: CGFloat = 80
  #else
    private let posterWidth: CGFloat = 48
  #endif

  // MARK: Computed Properties

  private var posterHeight: CGFloat { self.posterWidth / self.posterAspectRatio }

  // MARK: Content Properties

  var body: some View {
    Color.clear
      .overlay {
        NetworkAwareAsyncImage(
          url: self.imageURL,
          reducedQualityURL: self.smallImageURL,
          transaction: .init(animation: .default),
        ) { phase in
          if let image = phase.image {
            image.resizable()
              .scaledToFit()
              .overlay {
                self.outline.strokeBorder(.quinary, lineWidth: 1)
              }
              .clipShape(self.outline)
              .frame(width: self.posterWidth, height: self.posterHeight)
              .transaction { $0.animation = nil }
              .transition(.opacity)
          }
          else if phase.error != nil {
            Image(systemName: "photo.trianglebadge.exclamationmark")
              .foregroundStyle(.secondary)
          }
        }
        .id([self.imageURL, self.smallImageURL])
        .transition(.identity)
      }
      .frame(width: self.posterWidth, height: self.posterHeight)
      .accessibilityHidden(true)
  }
}

#if os(iOS)
  #Preview("Table and compact rows") {
    VStack(alignment: .leading) {
      ForEach([UserInterfaceSizeClass.regular, .compact], id: \.self) { sizeClass in
        ShowTableRow(
          imageURL: nil,
          smallImageURL: nil,
          primaryTitle: "Fool Night",
          secondaryTitle: "Ночь дурака",
        ) {
          MyListStatusLabel(status: .watching)

          if sizeClass == .compact {
            Text("12 эп.")
              .foregroundStyle(.secondary)
            Label("8", systemImage: "star.fill")
              .foregroundStyle(.secondary)
          }
        }
        .environment(\.horizontalSizeClass, sizeClass)
      }
    }
    .padding()
  }
#endif
