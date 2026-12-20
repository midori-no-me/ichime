import IchimeShow
import IchimeShowDetails
import SwiftUI

struct ShowDetailSections: View {
  // MARK: SwiftUI Properties

  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
  #endif

  // MARK: Properties

  let show: ShowDetails

  #if os(tvOS)
    private let cardHeight: CGFloat = 220
  #else
    private let cardHeight: CGFloat = 144
  #endif

  // MARK: Computed Properties

  @MainActor private var spacing: CGFloat {
    #if os(tvOS)
      48
    #else
      if UIDevice.current.userInterfaceIdiom == .phone || self.horizontalSizeClass == .compact {
        return 12
      }
      else {
        return 18
      }
    #endif
  }

  private var studioColumnCount: Int {
    #if os(tvOS)
      return 5
    #else
      return switch (self.horizontalSizeClass, self.verticalSizeClass) {
      case (.regular, .regular): 7
      default: 3
      }
    #endif
  }

  private var descriptionColumnCount: Int {
    #if os(tvOS)
      return 2
    #else
      return switch (self.horizontalSizeClass, self.verticalSizeClass) {
      case (.regular, .regular): 2
      default: 1
      }
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    if !self.show.studios.isEmpty || !self.show.descriptions.isEmpty {
      VStack(alignment: .leading, spacing: self.spacing) {
        SectionHeader("О тайтле")
          .frame(maxWidth: .infinity, alignment: .leading)

        ScrollView(.horizontal) {
          HStack(spacing: self.spacing) {
            ForEach(self.show.studios) { studio in
              self.card {
                self.studioCard(studio)
              }
              .containerRelativeFrame(.horizontal, count: self.studioColumnCount, span: 1, spacing: self.spacing)
            }

            ForEach(self.show.descriptions.indices, id: \.self) { index in
              self.card {
                self.descriptionCard(self.show.descriptions[index])
              }
              .containerRelativeFrame(.horizontal, count: self.descriptionColumnCount, span: 1, spacing: self.spacing)
            }
          }
          .frame(height: self.cardHeight)
        }
        .scrollIndicators(.hidden)
        #if os(tvOS)
          .scrollClipDisabled()
        #endif
      }
    }
  }

  // MARK: Content Methods

  private func studioCard(_ studio: ShowDetails.Studio) -> some View {
    VStack(spacing: 8) {
      Color.clear
        .overlay {
          AsyncImage(url: studio.imageURL) { phase in
            if let image = phase.image {
              image.resizable().scaledToFit()
            }
            else {
              Image(systemName: "building.2")
                .foregroundStyle(.secondary)
            }
          }
        }
        .accessibilityHidden(true)

      Text(verbatim: studio.name)
        .font(.caption.weight(.semibold))
        .lineLimit(1)
        .layoutPriority(1)
    }
    .padding(12)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.quaternary, in: .rect(cornerRadius: 12))
  }

  private func descriptionCard(_ description: ShowDescription) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      if !description.source.isEmpty {
        Text(verbatim: description.source)
          .font(.caption.weight(.semibold))
          .lineLimit(1)
          .layoutPriority(1)
      }

      Text(verbatim: description.continuousText)
        .font(.caption)
        .foregroundStyle(.secondary)
        .truncationMode(.tail)
    }
    .padding(16)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(.quaternary, in: .rect(cornerRadius: 12))
    .accessibilityElement(children: .combine)
  }

  @ViewBuilder
  private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
    #if os(tvOS)
      Button(action: {}, label: content)
        .buttonStyle(.borderless)
    #else
      content()
    #endif
  }
}
