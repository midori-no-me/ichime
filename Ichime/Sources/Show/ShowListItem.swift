import SwiftUI

struct ShowListItem<MetadataItems: View>: View {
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

  // MARK: Lifecycle

  private init(
    imageURL: URL?,
    smallImageURL: URL?,
    primaryTitle: String,
    secondaryTitle: String?,
    @ViewBuilder metadataItems: @escaping () -> MetadataItems,
  ) {
    self.imageURL = imageURL
    self.smallImageURL = smallImageURL
    self.primaryTitle = primaryTitle
    self.secondaryTitle = secondaryTitle
    self.metadataItems = metadataItems
  }

  // MARK: Content Properties

  var body: some View {
    HStack(spacing: self.artworkAndTextSpacing) {
      ShowListItemArtwork(imageURL: self.imageURL, smallImageURL: self.smallImageURL)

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
                HStack(spacing: self.metadataSpacing) {
                  ForEach(items.prefix(count)) { item in
                    if item.id != first.id {
                      Text(verbatim: "•")
                        .accessibilityHidden(true)
                    }

                    item
                  }
                }
                .fixedSize(horizontal: true, vertical: false)
              }

              first
            }
            .foregroundStyle(.secondary)
            .font(self.metadataFont)
            .lineLimit(1)
          }
        }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .contentShape(Rectangle())
  }
}

extension ShowListItem {
  struct NavigationLink<Value: Hashable>: View {
    // MARK: Properties

    private let value: Value?
    private let item: ShowListItem<MetadataItems>

    // MARK: Lifecycle

    init(
      value: Value?,
      imageURL: URL?,
      smallImageURL: URL? = nil,
      primaryTitle: String,
      secondaryTitle: String?,
      @ViewBuilder metadataItems: @escaping () -> MetadataItems,
    ) {
      self.value = value
      self.item = ShowListItem(
        imageURL: imageURL,
        smallImageURL: smallImageURL,
        primaryTitle: primaryTitle,
        secondaryTitle: secondaryTitle,
        metadataItems: metadataItems,
      )
    }

    // MARK: Content Properties

    var body: some View {
      SwiftUI.NavigationLink(value: self.value) {
        self.item
      }
    }
  }

  struct Button: View {
    // MARK: Properties

    private let action: @MainActor @Sendable () -> Void
    private let item: ShowListItem<MetadataItems>

    // MARK: Lifecycle

    init(
      action: @escaping @MainActor @Sendable () -> Void,
      imageURL: URL?,
      smallImageURL: URL? = nil,
      primaryTitle: String,
      secondaryTitle: String?,
      @ViewBuilder metadataItems: @escaping () -> MetadataItems,
    ) {
      self.action = action
      self.item = ShowListItem(
        imageURL: imageURL,
        smallImageURL: smallImageURL,
        primaryTitle: primaryTitle,
        secondaryTitle: secondaryTitle,
        metadataItems: metadataItems,
      )
    }

    // MARK: Content Properties

    var body: some View {
      SwiftUI.Button(action: self.action) {
        self.item
      }
    }
  }
}

private struct ShowListItemArtwork: View {
  // MARK: Properties

  let imageURL: URL?
  let smallImageURL: URL?

  private let outline = RoundedRectangle(cornerRadius: 6)

  #if os(tvOS)
    private let posterWidth: CGFloat = 96
  #else
    private let posterWidth: CGFloat = 48
  #endif

  // MARK: Computed Properties

  private var posterHeight: CGFloat { self.posterWidth / ShowArtwork.averageAspectRatio }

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
        ShowListItem.Button(
          action: {},
          imageURL: nil,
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
        .buttonStyle(.plain)
        .environment(\.horizontalSizeClass, sizeClass)
      }
    }
    .padding()
  }
#endif
