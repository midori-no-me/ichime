import SwiftUI

struct ShowCard: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  let imageURL: URL?
  let smallImageURL: URL?
  let topChip: String?
  let bottomMetadata: [String]
  let title: String
  let isPlaceholder: Bool

  #if os(tvOS)
    private let metadataChipsPadding: CGFloat = 12
    // Match the borderless button's image corner radius.
    private let cornerRadius: CGFloat = 24
    private let menuPreviewWidth: CGFloat = 280
  #else
    private let metadataChipsPadding: CGFloat = 6
    private let cornerRadius: CGFloat = 12
    private let menuPreviewWidth: CGFloat = 210
  #endif

  private let imageAspectRatio: CGFloat = 0.7123

  // MARK: Computed Properties

  private var metadataItems: [String] {
    guard let topChip = self.topChip else {
      return self.bottomMetadata
    }

    return [topChip] + self.bottomMetadata
  }

  // MARK: Lifecycle

  private init(
    imageURL: URL?,
    smallImageURL: URL? = nil,
    topChip: String?,
    bottomMetadata: [String],
    title: String,
    isPlaceholder: Bool = false,
  ) {
    self.imageURL = imageURL
    self.smallImageURL = smallImageURL
    self.topChip = topChip
    self.bottomMetadata = bottomMetadata
    self.title = title
    self.isPlaceholder = isPlaceholder
  }

  // MARK: Content Properties

  var body: some View {
    #if os(tvOS)
      if self.isPlaceholder {
        VStack {
          self.posterView

          self.captionView
        }
      }
      else {
        self.posterView

        self.captionView
      }
    #else
      VStack {
        self.posterView

        self.captionView
      }
      .contentShape(Rectangle())
    #endif
  }

  private var contextMenuPreview: some View {
    VStack(alignment: .leading, spacing: 8) {
      self.posterForContextMenuView

      VStack(alignment: .leading, spacing: 4) {
        self.captionForContextMenuView
          .frame(maxWidth: .infinity, alignment: .leading)

        if !self.metadataItems.isEmpty {
          self.metadataLineForContextMenuView(self.metadataItems)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
      }
      .font(.callout)
    }
    .frame(width: self.menuPreviewWidth)
    .padding(16)
    .background(.background)
  }

  @ViewBuilder
  private var posterView: some View {
    let outline = RoundedRectangle(cornerRadius: self.cornerRadius)
    let artwork = self.posterArtworkView
      .overlay {
        self.posterMetadataView
      }
      .containerShape(outline)

    #if os(tvOS)
      artwork
        .hoverEffect(.highlight)
    #else
      artwork
        .overlay {
          // Clipping a centered stroke leaves a one-point border inside the outline.
          outline.stroke(.quinary, lineWidth: 2)
        }
        .clipShape(outline)
    #endif
  }

  @ViewBuilder
  private var posterForContextMenuView: some View {
    let outline = ConcentricRectangle(corners: .concentric(minimum: .fixed(self.cornerRadius)), isUniform: true)

    self.posterArtworkView
      .imageQualityPreferenceOverride(.always)
      .overlay {
        // Clipping a centered stroke leaves a one-point border inside the outline.
        outline.stroke(.quinary, lineWidth: 2)
      }
      .clipShape(outline)
  }

  private var posterArtworkView: some View {
    Color.clear
      .aspectRatio(self.imageAspectRatio, contentMode: .fit)
      .fixedSize(horizontal: false, vertical: true)
      .overlay {
        NetworkAwareAsyncImage(
          url: self.imageURL,
          reducedQualityURL: self.smallImageURL,
          transaction: .init(animation: .default),
        ) { phase in
          Color.clear
            .background(.quaternary)
            .overlay {
              if self.isPlaceholder {
                EmptyView()
              }
              else if let image = phase.image {
                image.resizable()
                  .scaledToFill()
              }
              else if phase.error != nil {
                Image(systemName: "photo.trianglebadge.exclamationmark")
                  .font(.title2)
                  #if os(tvOS)
                    .foregroundStyle(self.isFocused ? .primary : .secondary)
                  #else
                    .foregroundStyle(.secondary)
                  #endif
              }
              else if self.imageURL != nil || self.smallImageURL != nil {
                Image(systemName: "photo")
                  .font(.title2)
                  #if os(tvOS)
                    .foregroundStyle(self.isFocused ? .primary : .secondary)
                  #else
                    .foregroundStyle(.secondary)
                  #endif
              }
              else {
                EmptyView()
              }
            }
        }
      }
  }

  private var captionView: some View {
    self.titleText
      .lineLimit(2, reservesSpace: true)
      .multilineTextAlignment(.center)
      .font(.caption)
      #if os(tvOS)
        .foregroundStyle(self.isFocused ? .primary : .secondary)
      #else
        .fontWeight(.semibold)
      #endif
      .redacted(reason: self.isPlaceholder ? .placeholder : [])
  }

  private var captionForContextMenuView: some View {
    self.titleText
      .multilineTextAlignment(.leading)
  }

  private var titleText: some View {
    Text(verbatim: self.title.isEmpty ? " " : self.title)
      .accessibilityHidden(self.title.isEmpty)
  }

  private var posterMetadataView: some View {
    VStack(spacing: 0) {
      if let topChip = self.topChip {
        DarkBorderedChip(size: .small) {
          Text(topChip)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      Spacer(minLength: 0)

      if !self.bottomMetadata.isEmpty {
        VStack(alignment: .trailing) {
          ForEach(self.bottomMetadata.indices, id: \.self) { index in
            self.metadataItemView(text: self.bottomMetadata[index])
          }
        }
        .foregroundStyle(.primary)
      }
    }
    .padding(self.metadataChipsPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background {
      if !self.bottomMetadata.isEmpty {
        ArtworkShade()
      }
    }
    .environment(\.colorScheme, .dark)
  }

  // MARK: Content Methods

  private func metadataItemView(text: String) -> some View {
    Text(text)
      .font(.caption2)
      .frame(maxWidth: .infinity, alignment: .trailing)
      .lineLimit(1)
  }

  private func metadataLineForContextMenuView(_ items: [String]) -> some View {
    Text(items.joined(separator: " • "))
      .multilineTextAlignment(.leading)
      .foregroundStyle(.secondary)
  }
}

extension ShowCard {
  struct NavigationLink<Value: Hashable>: View {
    // MARK: Properties

    private let value: Value?
    private let card: ShowCard

    // MARK: Lifecycle

    init(
      value: Value?,
      imageURL: URL?,
      smallImageURL: URL? = nil,
      topChip: String?,
      bottomMetadata: [String],
      title: String,
    ) {
      self.value = value
      self.card = ShowCard(
        imageURL: imageURL,
        smallImageURL: smallImageURL,
        topChip: topChip,
        bottomMetadata: bottomMetadata,
        title: title,
      )
    }

    // MARK: Content Properties

    var body: some View {
      SwiftUI.NavigationLink(value: self.value) {
        self.card
      }
      #if os(tvOS)
        .buttonStyle(.borderless)
      #else
        .buttonStyle(.plain)
      #endif
    }

    // MARK: Content Methods

    func showCardContextMenu<MenuItems: View>(
      @ViewBuilder menuItems: () -> MenuItems
    ) -> some View {
      self.contextMenu(menuItems: menuItems) {
        self.card.contextMenuPreview
      }
    }
  }

  struct Button: View {
    // MARK: Properties

    private let action: @MainActor @Sendable () -> Void
    private let card: ShowCard

    // MARK: Lifecycle

    init(
      action: @escaping @MainActor @Sendable () -> Void,
      imageURL: URL?,
      smallImageURL: URL? = nil,
      topChip: String?,
      bottomMetadata: [String],
      title: String,
    ) {
      self.action = action
      self.card = ShowCard(
        imageURL: imageURL,
        smallImageURL: smallImageURL,
        topChip: topChip,
        bottomMetadata: bottomMetadata,
        title: title,
      )
    }

    // MARK: Content Properties

    var body: some View {
      SwiftUI.Button(action: self.action) {
        self.card
      }
      #if os(tvOS)
        .buttonStyle(.borderless)
      #else
        .buttonStyle(.plain)
      #endif
    }

    // MARK: Content Methods

    func showCardContextMenu<MenuItems: View>(
      @ViewBuilder menuItems: () -> MenuItems
    ) -> some View {
      self.contextMenu(menuItems: menuItems) {
        self.card.contextMenuPreview
      }
    }
  }
}

extension ShowCard {
  static var placeholder: some View {
    Placeholder()
  }

  private struct Placeholder: View {
    // MARK: SwiftUI Properties

    @State private var labelLength = Int.random(in: 8...36)

    // MARK: Content Properties

    var body: some View {
      ShowCard(
        imageURL: nil,
        topChip: nil,
        bottomMetadata: [],
        title: String(repeating: ".", count: self.labelLength),
        isPlaceholder: true,
      )
    }
  }
}

#Preview("Horizontal Row") {
  let cards: [ShowCard.Button?] = [
    nil,
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/35594.18010109794.jpg")!,
      topChip: "9.05",
      bottomMetadata: ["Фильм", "Осень 2025"],
      title: "Chainsaw Man Movie: Reze-hen",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/38695.19793837204.jpg")!,
      topChip: "6.80",
      bottomMetadata: ["Осень 2026"],
      title: "Mezametara Saikyou Soubi to Uchuusenmochi Datta node, Ikkodate Mezashite Youhei toshite Jiyuu ni Ikitai",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
      topChip: "8.35",
      bottomMetadata: ["ONA", "Осень 2026"],
      title: "Fool Night",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/37484.7695567764.jpg")!,
      topChip: "7.40",
      bottomMetadata: ["Осень 2026"],
      title: "Romelia Senki",
    ),
  ]

  NavigationStack {
    ScrollView(.vertical) {
      ScrollView(.horizontal) {
        ShowCardHStack(cards: Array(cards.indices), loadMore: nil) { index in
          if let card = cards[index] {
            card
          }
          else {
            ShowCard.placeholder
          }
        }
        .padding()
      }
      .scrollIndicators(.hidden)
    }
  }
  .imageQualityPreferenceOverride(.always)
}
