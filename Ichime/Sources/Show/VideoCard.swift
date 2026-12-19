import SwiftUI

struct VideoCard<Label: View>: View {
  // MARK: Properties

  let imageURL: URL?
  let topChips: [String]
  let bottomChips: [String]
  let label: Label
  var isPlaceholder = false

  private let cornerRadius: CGFloat = 12
  private let metadataChipsPadding: CGFloat = 6
  private let chipSpacing: CGFloat = 4
  private let textInsideChipPadding: CGFloat = 4
  private var imageAspectRatio: CGFloat = 16 / 9

  // MARK: Content Properties

  var body: some View {
    VStack {
      Color.clear
        .aspectRatio(self.imageAspectRatio, contentMode: .fit)
        .fixedSize(horizontal: false, vertical: true)
        .overlay {
          AsyncImage(url: self.imageURL, transaction: .init(animation: .default)) { phase in
            let hasArtwork = phase.image != nil && !self.isPlaceholder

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
                }
                else if self.imageURL != nil && phase.image == nil {
                  Image(systemName: "photo")
                }
                else if self.imageURL != nil {
                  ProgressView()
                }
                else {
                  EmptyView()
                }
              }
              .overlay {
                VStack(spacing: 0) {
                  HStack(spacing: self.chipSpacing) {
                    ForEach(self.topChips, id: \.self) { chip in
                      self.chipView(text: chip)
                    }
                  }
                  .frame(maxWidth: .infinity, alignment: .leading)
                  .padding(self.metadataChipsPadding)

                  Spacer(minLength: 0)

                  if !self.bottomChips.isEmpty {
                    VStack(alignment: .trailing) {
                      ForEach(self.bottomChips, id: \.self) { chip in
                        self.metadataView(text: chip)
                      }
                    }
                    .foregroundStyle(hasArtwork ? Color.white : Color.primary)
                    .padding(self.metadataChipsPadding)
                  }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .background {
                  if hasArtwork, !self.bottomChips.isEmpty {
                    ArtworkShade()
                  }
                }
              }
          }
        }
        .overlay {
          RoundedRectangle(cornerRadius: self.cornerRadius, style: .circular)
            .strokeBorder(.quinary, lineWidth: 1)
        }
        .clipShape(.rect(cornerRadius: self.cornerRadius, style: .circular))

      self.label
        .lineLimit(2, reservesSpace: true)
        .multilineTextAlignment(.center)
        .font(.caption)
        .fontWeight(.semibold)
        .redacted(reason: self.isPlaceholder ? .placeholder : [])
    }
    .accessibilityHidden(self.isPlaceholder)
  }

  // MARK: Content Methods

  private func chipView(text: String) -> some View {
    Text(text)
      .font(.caption2)
      .padding(self.textInsideChipPadding)
      .background(.thinMaterial)
      .clipShape(.rect(cornerRadius: self.cornerRadius - self.metadataChipsPadding, style: .circular))
  }

  private func metadataView(text: String) -> some View {
    Text(text)
      .font(.caption2)
      .frame(maxWidth: .infinity, alignment: .trailing)
      .lineLimit(1)
  }
}

extension VideoCard where Label == Text {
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
      VideoCard(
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
  let cards: [VideoCard<Text>?] = [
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
        VideoCardHStack(cards: Array(cards.indices), loadMore: nil) { index in
          if let card = cards[index] {
            card
          }
          else {
            VideoCard.placeholder
          }
        }
        .padding()
      }
      .scrollIndicators(.hidden)
    }
  }
}
