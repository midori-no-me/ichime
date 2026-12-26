import IchimeSettings
import OrderedCollections
import SwiftUI

struct ShowCard<Label: View>: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  let imageURL: URL?
  var smallImageURL: URL?
  let topChips: [String]
  let bottomChips: [String]
  let label: Label
  var isPlaceholder = false

  #if os(tvOS)
    private let metadataChipsPadding: CGFloat = 12
    private let chipSpacing: CGFloat = 6
    private let textInsideChipPadding: CGFloat = 6
    // Match the borderless button's image corner radius.
    private let cornerRadius: CGFloat = 24
    private let menuPreviewWidth: CGFloat = 280
  #else
    private let metadataChipsPadding: CGFloat = 6
    private let chipSpacing: CGFloat = 4
    private let textInsideChipPadding: CGFloat = 4
    private let cornerRadius: CGFloat = 12
    private let menuPreviewWidth: CGFloat = 210
  #endif

  private let imageAspectRatio: CGFloat = 0.7123

  // MARK: Computed Properties

  private var minimumChipCornerRadius: CGFloat {
    self.cornerRadius - self.metadataChipsPadding
  }

  private var metadataItems: [String] {
    var metadata: [String] = []
    metadata.append(contentsOf: self.topChips)
    metadata.append(contentsOf: self.bottomChips)

    return metadata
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

  fileprivate var contextMenuPreview: some View {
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
    self.label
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
    self.label
      .multilineTextAlignment(.leading)
  }

  private var posterMetadataView: some View {
    VStack(spacing: 0) {
      HStack(spacing: self.chipSpacing) {
        ForEach(self.topChips, id: \.self) { chip in
          self.chipView(text: chip)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)

      Spacer(minLength: 0)

      if !self.bottomChips.isEmpty {
        VStack(alignment: .trailing) {
          ForEach(self.bottomChips.indices, id: \.self) { index in
            self.metadataItemView(text: self.bottomChips[index])
          }
        }
        .foregroundStyle(.primary)
        .colorScheme(.dark)
      }
    }
    .padding(self.metadataChipsPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background {
      if !self.bottomChips.isEmpty {
        ArtworkShade()
      }
    }
  }

  // MARK: Content Methods

  private func chipView(text: String) -> some View {
    Text(text)
      .font(.caption2)
      .padding(self.textInsideChipPadding)
      .background(
        .thinMaterial,
        in: ConcentricRectangle(corners: .concentric(minimum: .fixed(self.minimumChipCornerRadius)), isUniform: true),
      )
  }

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

extension View {
  func showCardContextMenu<Label: View, MenuItems: View>(
    preview card: ShowCard<Label>,
    @ViewBuilder menuItems: @escaping () -> MenuItems,
  ) -> some View {
    self.modifier(ShowCardContextMenu(card: card, menuItems: menuItems))
  }
}

private struct ShowCardContextMenu<Label: View, MenuItems: View>: ViewModifier {
  // MARK: SwiftUI Properties

  @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder:
    OrderedSet<PreferredTitleLanguage>

  // MARK: Properties

  let card: ShowCard<Label>
  @ViewBuilder let menuItems: () -> MenuItems

  // MARK: Content Methods

  func body(content: Content) -> some View {
    content.contextMenu(menuItems: self.menuItems) {
      // The system hosts the preview separately from the source card.
      self.card.contextMenuPreview
        .environment(\.preferredTitleLanguageOrder, self.preferredTitleLanguageOrder)
    }
  }
}

extension ShowCard where Label == Text {
  static var placeholder: some View {
    Placeholder()
  }

  init(imageURL: URL?, topChips: [String], bottomChips: [String], label: String, isPlaceholder: Bool = false) {
    self.init(
      imageURL: imageURL,
      topChips: topChips,
      bottomChips: bottomChips,
      label: Text(verbatim: label),
      isPlaceholder: isPlaceholder,
    )
  }

  private struct Placeholder: View {
    // MARK: SwiftUI Properties

    @State private var labelLength = Int.random(in: 8...36)

    // MARK: Content Properties

    var body: some View {
      ShowCard(
        imageURL: nil,
        topChips: [],
        bottomChips: [],
        label: String(repeating: ".", count: self.labelLength),
        isPlaceholder: true,
      )
    }
  }
}

#Preview("Horizontal Row") {
  let cards: [ShowCard<Text>?] = [
    nil,
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/35594.18010109794.jpg")!,
      topChips: ["9.05"],
      bottomChips: ["Фильм", "Осень 2025"],
      label: "Chainsaw Man Movie: Reze-hen",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/38695.19793837204.jpg")!,
      topChips: ["6.80"],
      bottomChips: ["Осень 2026"],
      label: "Mezametara Saikyou Soubi to Uchuusenmochi Datta node, Ikkodate Mezashite Youhei toshite Jiyuu ni Ikitai",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
      topChips: ["8.35"],
      bottomChips: ["ONA", "Осень 2026"],
      label: "Fool Night",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/37484.7695567764.jpg")!,
      topChips: ["7.40"],
      bottomChips: ["Осень 2026"],
      label: "Romelia Senki",
    ),
  ]

  NavigationStack {
    ScrollView(.vertical) {
      ScrollView(.horizontal) {
        ShowCardHStack(cards: Array(cards.indices), loadMore: nil) { index in
          if let card = cards[index] {
            Button {
            } label: {
              card
            }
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
