import IchimeSettings
import OrderedCollections
import SwiftUI

struct ShowRow<Label: View>: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  let imageURL: URL?
  var smallImageURL: URL?
  let topChip: String?
  let metadataItems: [String]
  let label: Label
  let secondaryLabel: Label?

  #if os(tvOS)
    private let metadataChipsPadding: CGFloat = 12
    // Match the borderless button's image corner radius.
    private let cornerRadius: CGFloat = 24
    private let menuPreviewWidth: CGFloat = 280
    private let posterAndTextSpacing: CGFloat = 24
    private let titlesSpacing: CGFloat = 6
    private let titlesAndMetadataSpacing: CGFloat = 24
    private let textPadding = EdgeInsets(top: 16, leading: 0, bottom: 16, trailing: 16)
    private let primaryLabelFont: Font = .callout
    private let secondaryLabelFont: Font = .callout
    private let metadataLineFont: Font = .callout
  #else
    private let metadataChipsPadding: CGFloat = 6
    private let cornerRadius: CGFloat = 12
    private let menuPreviewWidth: CGFloat = 210
    private let posterAndTextSpacing: CGFloat = 16
    private let titlesSpacing: CGFloat = 4
    private let titlesAndMetadataSpacing: CGFloat = 16
    private let textPadding = EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
    private let primaryLabelFont: Font = .subheadline
    private let secondaryLabelFont: Font = .subheadline
    private let metadataLineFont: Font = .caption

  #endif

  private let imageAspectRatio: CGFloat = 0.7123
  private var layout = ShowCardLayout()

  // MARK: Content Properties

  var body: some View {
    #if os(tvOS)
      HStack(alignment: .top, spacing: self.posterAndTextSpacing) {
        self.posterView

        Color.clear
          .overlay(alignment: .topLeading) {
            self.textContent
          }
      }
      .contentShape(Rectangle())
    #else
      HStack(alignment: .top, spacing: self.posterAndTextSpacing) {
        self.posterView
        self.textContent
      }
      .contentShape(Rectangle())
    #endif
  }

  private var captionView: some View {
    self.label
      .font(self.primaryLabelFont)
      #if !os(tvOS)
        .fontWeight(.semibold)
      #endif
  }

  @ViewBuilder
  private var posterView: some View {
    let artwork = self.posterArtworkView
      .overlay {
        self.posterMetadataView
      }
      .containerRelativeFrame(.horizontal, count: self.layout.columnCount, span: 1, spacing: self.layout.spacing)

    #if os(tvOS)
      artwork
        .clipped()
    #else
      let outline = RoundedRectangle(cornerRadius: self.cornerRadius)

      artwork
        .containerShape(outline)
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
              if let image = phase.image {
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

  private var posterMetadataView: some View {
    VStack {
      if let topChip = self.topChip {
        DarkBorderedChip(size: .small) {
          Text(topChip)
        }
        .frame(maxWidth: .infinity, alignment: .leading)

        Spacer()
      }
    }
    .padding(self.metadataChipsPadding)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .environment(\.colorScheme, .dark)
  }

  private var textContent: some View {
    VStack(alignment: .leading, spacing: self.titlesAndMetadataSpacing) {
      VStack(alignment: .leading, spacing: self.titlesSpacing) {
        self.captionView
          .layoutPriority(2)  // Text in this view will be trimmed second to save vertical space

        if let secondaryLabel = self.secondaryLabel {
          self.secondaryLabelView(secondaryLabel: secondaryLabel)
            .layoutPriority(1)  // Text in this view will be trimmed first to save vertical space
        }
      }

      if !self.metadataItems.isEmpty {
        self.metadataLineView(self.metadataItems)
          .layoutPriority(3)  // Give metadata priority over the title group
      }
    }
    .padding(self.textPadding)
  }

  // MARK: Content Methods

  private func metadataLineView(_ items: [String]) -> some View {
    Text(items.joined(separator: " • "))
      .font(self.metadataLineFont)
      .foregroundStyle(.secondary)
  }

  private func secondaryLabelView(secondaryLabel: Label) -> some View {
    secondaryLabel
      .font(self.secondaryLabelFont)
      .foregroundStyle(.secondary)
  }
}

extension ShowRow where Label == Text {
  init(
    imageURL: URL?,
    topChip: String?,
    metadataItems: [String],
    label: String,
    secondaryLabel: String? = nil,
  ) {
    self.init(
      imageURL: imageURL,
      topChip: topChip,
      metadataItems: metadataItems,
      label: Text(verbatim: label),
      secondaryLabel: secondaryLabel.map { Text(verbatim: $0) },
    )
  }
}

#Preview("List") {
  let rows: [ShowRow<Text>] = [
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/35594.18010109794.jpg")!,
      topChip: "9.05",
      metadataItems: ["Фильм", "Осень 2025"],
      label: "Chainsaw Man Movie: Reze-hen",
      secondaryLabel: "Человек-бензопила: История Резе",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/38695.19793837204.jpg")!,
      topChip: "6.80",
      metadataItems: ["Осень 2026"],
      label: "Mezametara Saikyou Soubi to Uchuusenmochi Datta node, Ikkodate Mezashite Youhei toshite Jiyuu ni Ikitai",
      secondaryLabel:
        "Я очнулся будучи пилотом сильнейшего космического корабля, а потому решил стать межгалактическим наёмником",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
      topChip: "8.35",
      metadataItems: ["ONA", "Осень 2026"],
      label: "Fool Night",
      secondaryLabel: "Ночь дурака",
    ),
    .init(
      imageURL: URL(string: "https://smotret-anime.app/posters/37484.7695567764.jpg")!,
      topChip: "7.40",
      metadataItems: ["Осень 2026"],
      label: "Romelia Senki",
      secondaryLabel: "Военная хроника Ромелии",
    ),
  ]

  NavigationStack {
    List {
      ForEach(rows.indices, id: \.self) { index in
        rows[index]
      }
    }
    .listStyle(.plain)
  }
  .imageQualityPreferenceOverride(.always)
}
