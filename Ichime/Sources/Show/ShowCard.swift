import SwiftUI

struct ShowCard: View {
  let imageURL: URL?
  let topChips: [String]
  let bottomChips: [String]
  let label: String
  var isPlaceholder = false

  static var placeholder: Self {
    Self(imageURL: nil, topChips: [], bottomChips: [], label: "...........", isPlaceholder: true)
  }

  private let cornerRadius: CGFloat = 12
  private let metadataChipsPadding: CGFloat = 6
  private let chipSpacing: CGFloat = 4
  private let textInsideChipPadding: CGFloat = 4
  private var imageAspectRatio: CGFloat = 0.7123

  var body: some View {
    VStack {
      Color.clear
        .aspectRatio(self.imageAspectRatio, contentMode: .fit)
        .fixedSize(horizontal: false, vertical: true)
        .overlay {
          AsyncImage(url: self.imageURL, transaction: .init(animation: .default)) { phase in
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
            else if phase.image == nil {
              Image(systemName: "photo")
            }
            else {
              ProgressView()
            }
          }
        }
        .background(.secondary)
        .overlay(alignment: .center) {
          VStack {
            HStack(spacing: self.chipSpacing) {
              ForEach(self.topChips, id: \.self) { chip in
                self.chipView(text: chip)
              }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(self.metadataChipsPadding)

            Spacer()

            if !self.bottomChips.isEmpty {
              ZStack(alignment: .bottom) {
                Rectangle()
                  .fill(
                    LinearGradient(
                      gradient: .init(colors: [.clear, .black.opacity(0.7)]),
                      startPoint: .center,
                      endPoint: .bottom
                    )
                  )

                VStack(alignment: .trailing) {
                  ForEach(self.bottomChips, id: \.self) { chip in
                    Text(chip)
                  }
                }
                .font(.caption2)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .lineLimit(1)
                .padding(8)
              }
            }
          }
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .overlay {
          RoundedRectangle(cornerRadius: self.cornerRadius, style: .circular)
            .strokeBorder(.quinary, lineWidth: 1)
        }
        .clipShape(.rect(cornerRadius: self.cornerRadius, style: .circular))

      Text(self.label.isEmpty ? " " : self.label)
        .lineLimit(2, reservesSpace: true)
        .multilineTextAlignment(.center)
        .font(.caption)
        .fontWeight(.semibold)
        .redacted(reason: self.isPlaceholder ? .placeholder : [])
        .accessibilityHidden(self.label.isEmpty)
    }
    .accessibilityHidden(self.isPlaceholder)
  }

  private func chipView(text: String) -> some View {
    Text(text)
      .font(.caption2)
      .padding(self.textInsideChipPadding)
      .background(.thickMaterial)
      .clipShape(.rect(cornerRadius: self.cornerRadius - self.metadataChipsPadding, style: .circular))
  }
}

#Preview("Horizontal Row") {
  let loadedCard = ShowCard(
    imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!,
    topChips: ["9.32"],
    bottomChips: ["Фильм", "Лето 2025"],
    label: "Fools Night"
  )

  NavigationStack {
    ScrollView(.vertical) {
      ScrollView(.horizontal) {
        LazyHStack(alignment: .top, spacing: 12) {
          ForEach(0..<100) { index in
            (index < 1 ? ShowCard.placeholder : loadedCard)
              .containerRelativeFrame(
                .horizontal,
                count: 4,
                span: 1,
                spacing: 12
              )
          }
        }
        .padding()
        .scrollClipDisabled()
      }
      .scrollIndicators(.hidden)
    }
    .background(Color.gray.ignoresSafeArea())
  }
}
