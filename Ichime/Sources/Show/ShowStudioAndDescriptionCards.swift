import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct ShowStudioAndDescriptionCards: View {
  // MARK: SwiftUI Properties

  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
  #endif

  // MARK: Properties

  let show: ShowDetails
  let website: Website
  let showDetailsService: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService
  let onSelectDescription: (ShowDescription) -> Void

  #if os(tvOS)
    private let cardHeight: CGFloat = 300
    private let cardPadding: CGFloat = 18
  #else
    private let cardHeight: CGFloat = 150
    private let cardPadding: CGFloat = 12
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
      case (.regular, .regular): 5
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
    VStack(alignment: .leading) {
      Section(header: SectionHeader("О тайтле")) {
        ScrollView(.horizontal) {
          HStack(spacing: self.spacing) {
            ForEach(self.show.studios) { studio in
              NavigationLink {
                StudioShowsView(
                  studio: studio,
                  website: self.website,
                  showDetailsService: self.showDetailsService,
                  episodeTranslationService: self.episodeTranslationService,
                  catalogService: self.catalogService,
                )
              } label: {
                self.studioCard(studio)
                  .padding(self.cardPadding)
                  .contentShape(Rectangle())
              }
              .modifier(AboutTitleCardStyle())
              .containerRelativeFrame(.horizontal, count: self.studioColumnCount, span: 1, spacing: self.spacing)
            }

            ForEach(self.show.descriptions.indices, id: \.self) { index in
              let description = self.show.descriptions[index]

              Button {
                self.onSelectDescription(description)
              } label: {
                self.descriptionCard(description)
                  .padding(self.cardPadding)
                  .contentShape(Rectangle())
              }
              .modifier(AboutTitleCardStyle())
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
    #if os(tvOS)
      .focusSection()
    #endif
  }

  // MARK: Content Methods

  private func studioCard(_ studio: ShowDetails.Studio) -> some View {
    VStack(alignment: .center, spacing: self.cardPadding) {
      Color.clear
        .overlay {
          AsyncImage(url: studio.imageURL) { phase in
            if let image = phase.image {
              image.resizable().scaledToFit()
            }
            else {
              Image(systemName: "building.2")
                .font(.title2)
                .foregroundStyle(.secondary)
            }
          }
        }
        .accessibilityHidden(true)

      Text(verbatim: studio.name)
        .font(.caption)
        .lineLimit(1)
        .layoutPriority(1)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }

  private func descriptionCard(_ description: ShowDescription) -> some View {
    VStack(alignment: .leading, spacing: self.cardPadding) {
      Text(verbatim: description.source)
        .font(.caption)
        .lineLimit(1)
        .layoutPriority(1)

      Text(verbatim: description.continuousText)
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .truncationMode(.tail)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .accessibilityElement(children: .combine)
  }
}

private struct AboutTitleCardStyle: ViewModifier {
  func body(content: Content) -> some View {
    #if os(tvOS)
      content.buttonStyle(.card)
    #else
      content
        .buttonStyle(.plain)
        .background(.quaternary, in: .rect(cornerRadius: 12))
    #endif
  }
}
