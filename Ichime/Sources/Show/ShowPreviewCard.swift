import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct ShowPreviewCard: View {
  // MARK: Properties

  let show: ShowPreview
  let website: Website
  let showDetailsService: ShowDetailsService
  var showsSeason = true

  // MARK: Computed Properties

  private var bottomChips: [String] {
    var chips: [String] = []

    let hiddenKind: ShowKind =
      switch self.website {
      case .anime365: .tv
      case .hentai365: .ova
      }

    if let kind = self.show.kind, kind != hiddenKind {
      chips.append(kind.cardLabel)
    }

    if self.showsSeason, let season = self.show.airingSeason {
      chips.append(season.cardLabel)
    }

    return chips
  }

  // MARK: Content Properties

  var body: some View {
    NavigationLink {
      ShowDetailView(
        service: self.showDetailsService,
        showID: self.show.id,
        title: self.show.title,
        website: self.website,
      )
    } label: {
      ShowCard(
        imageURL: self.show.posterURL,
        topChips: self.show.myAnimeListScore.map { [ShowScoreFormatter.string(for: $0)] } ?? [],
        bottomChips: self.bottomChips,
        label: ShowTitleView(title: self.show.title),
      )
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
  }
}
