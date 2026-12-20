import IchimeShow
import IchimeUtils
import SwiftUI

struct EpisodeCard: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  let episode: Show.Episode

  #if os(tvOS)
    private let metadataChipsPadding: CGFloat = 12
    // Match the borderless button's image corner radius.
    private let cornerRadius: CGFloat = 24
  #else
    private let metadataChipsPadding: CGFloat = 6
    private let cornerRadius: CGFloat = 12
  #endif

  // MARK: Content Properties

  var body: some View {
    #if os(tvOS)
      self.artwork

      self.caption
    #else
      VStack {
        self.artwork

        self.caption
      }
      .contentShape(Rectangle())
    #endif
  }

  private var artwork: some View {
    RoundedRectangle(cornerRadius: self.cornerRadius, style: .circular)
      .fill(.quaternary)
      .aspectRatio(1, contentMode: .fit)
      .fixedSize(horizontal: false, vertical: true)
      .overlay {
        Group {
          if self.episode.type == .preview {
            Image(systemName: "popcorn")
              .accessibilityLabel("Трейлер")
          }
          else {
            Text(self.episode.number, format: .number.grouping(.never))
              .fontDesign(.rounded)
              .lineLimit(1)
              .minimumScaleFactor(0.25)
          }
        }
        .font(.largeTitle.weight(.semibold))
        #if os(tvOS)
          .foregroundStyle(self.isFocused ? .primary : .secondary)
        #else
          .foregroundStyle(.secondary)
        #endif
        .padding()
      }
      .overlay(alignment: .bottomTrailing) {
        if let uploadedAt = self.episode.uploadedAt {
          Text(uploadedAt, format: EpisodeReleaseDateFormatter(.compact, relativeTo: .now))
            .font(.caption2)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .padding(self.metadataChipsPadding)
        }
      }
      #if os(tvOS)
        .hoverEffect(.highlight)
      #endif
  }

  private var caption: some View {
    Text(verbatim: self.episode.label)
      .lineLimit(1, reservesSpace: true)
      .multilineTextAlignment(.center)
      .font(.caption)
      #if os(tvOS)
        .foregroundStyle(self.isFocused ? .primary : .secondary)
      #else
        .fontWeight(.semibold)
      #endif
  }
}
