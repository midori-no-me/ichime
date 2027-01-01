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
  let metadataItems: [String]
  let title: String
  let isPlaceholder: Bool

  #if os(tvOS)
    private let metadataChipsPadding: CGFloat = 12
    // Match the borderless button's image corner radius.
    private let cornerRadius: CGFloat = 24
  #else
    private let metadataChipsPadding: CGFloat = 6
    private let cornerRadius: CGFloat = 12
  #endif

  private let imageAspectRatio: CGFloat = 0.7123

  // MARK: Lifecycle

  private init(
    imageURL: URL?,
    smallImageURL: URL? = nil,
    topChip: String?,
    metadataItems: [String],
    title: String,
    isPlaceholder: Bool = false,
  ) {
    self.imageURL = imageURL
    self.smallImageURL = smallImageURL
    self.topChip = topChip
    self.metadataItems = metadataItems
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
    ContextMenuPreview(
      artwork: self.posterArtworkView,
      cornerRadius: self.cornerRadius,
      title: self.title,
      metadataItems: self.topChip.map { [$0] + self.metadataItems } ?? self.metadataItems,
    )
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
    Text(verbatim: self.title.isEmpty ? " " : self.title)
      .accessibilityHidden(self.title.isEmpty)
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

  private var posterMetadataView: some View {
    VStack(spacing: 0) {
      if let topChip = self.topChip {
        DarkBorderedChip(size: .small) {
          Text(topChip)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      Spacer(minLength: 0)

      if !self.metadataItems.isEmpty {
        VStack(alignment: .trailing) {
          ForEach(self.metadataItems.indices, id: \.self) { index in
            self.metadataItemView(text: self.metadataItems[index])
          }
        }
        .foregroundStyle(.primary)
      }
    }
    .padding(self.metadataChipsPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background {
      if !self.metadataItems.isEmpty {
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
}

extension ShowCard {
  private struct ContextMenuPreview<Artwork: View>: View {
    // MARK: Properties

    let artwork: Artwork
    let cornerRadius: CGFloat
    let title: String
    let metadataItems: [String]

    private let width: CGFloat = 210

    // MARK: Content Properties

    var body: some View {
      VStack(alignment: .leading, spacing: 8) {
        self.posterView

        VStack(alignment: .leading, spacing: 4) {
          Text(verbatim: self.title.isEmpty ? " " : self.title)
            .accessibilityHidden(self.title.isEmpty)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)

          if !self.metadataItems.isEmpty {
            Text(self.metadataItems.joined(separator: " • "))
              .multilineTextAlignment(.leading)
              .foregroundStyle(.secondary)
              .frame(maxWidth: .infinity, alignment: .leading)
          }
        }
        .font(.callout)
      }
      .frame(width: self.width)
      .padding(16)
      .background(.background)
    }

    private var posterView: some View {
      let outline = ConcentricRectangle(corners: .concentric(minimum: .fixed(self.cornerRadius)), isUniform: true)

      return self.artwork
        .imageQualityPreferenceOverride(.always)
        .overlay {
          // Clipping a centered stroke leaves a one-point border inside the outline.
          outline.stroke(.quinary, lineWidth: 2)
        }
        .clipShape(outline)
    }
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
      metadataItems: [String],
      title: String,
    ) {
      self.value = value
      self.card = ShowCard(
        imageURL: imageURL,
        smallImageURL: smallImageURL,
        topChip: topChip,
        metadataItems: metadataItems,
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
      metadataItems: [String],
      title: String,
    ) {
      self.action = action
      self.card = ShowCard(
        imageURL: imageURL,
        smallImageURL: smallImageURL,
        topChip: topChip,
        metadataItems: metadataItems,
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
        metadataItems: [],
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
      metadataItems: ["Фильм", "Осень 2025"],
      title: "Chainsaw Man Movie: Reze-hen",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/38695.19793837204.jpg")!,
      topChip: "6.80",
      metadataItems: ["Осень 2026"],
      title: "Mezametara Saikyou Soubi to Uchuusenmochi Datta node, Ikkodate Mezashite Youhei toshite Jiyuu ni Ikitai",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
      topChip: "8.35",
      metadataItems: ["ONA", "Осень 2026"],
      title: "Fool Night",
    ),
    .init(
      action: {},
      imageURL: URL(string: "https://smotret-anime.app/posters/37484.7695567764.jpg")!,
      topChip: "7.40",
      metadataItems: ["Осень 2026"],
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
