import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import SwiftUI

struct ShowPreviewCard: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite

  // MARK: Properties

  private let id: Int
  private let title: ShowTitle
  private let posterURL: URL?
  private let smallPosterURL: URL?
  private let kind: ShowKind?
  private let myAnimeListScore: Double?
  private let airingSeason: AiringSeason?
  private let showsSeason: Bool
  private let showsDefaultKind: Bool

  // MARK: Computed Properties

  private var bottomChips: [String] {
    var chips: [String] = []

    let hiddenKind: ShowKind =
      switch self.activeWebsite {
      case .anime365: .tv
      case .hentai365: .ova
      }

    if let kind = self.kind, self.showsDefaultKind || kind != hiddenKind {
      chips.append(kind.cardLabel)
    }

    if self.showsSeason, let season = self.airingSeason {
      chips.append(season.cardLabel)
    }

    return chips
  }

  // MARK: Lifecycle

  init(
    show: ShowPreview,
    showsSeason: Bool = true,
  ) {
    self.id = show.id
    self.title = show.title
    self.posterURL = show.posterURL
    self.smallPosterURL = show.smallPosterURL
    self.kind = show.kind
    self.myAnimeListScore = show.myAnimeListScore
    self.airingSeason = show.airingSeason
    self.showsSeason = showsSeason
    self.showsDefaultKind = false
  }

  init(show: ShowDetails.RelatedShowPreview) {
    self.id = show.id
    self.title = show.title
    self.posterURL = show.posterURL
    self.smallPosterURL = show.smallPosterURL
    self.kind = show.kind
    self.myAnimeListScore = show.myAnimeListScore
    self.airingSeason = show.airingSeason
    self.showsSeason = true
    self.showsDefaultKind = true
  }

  // MARK: Content Properties

  var body: some View {
    let card = ShowCard(
      imageURL: self.posterURL,
      smallImageURL: self.smallPosterURL,
      topChips: self.myAnimeListScore.map { [ShowScoreFormatter.string(for: $0)] } ?? [],
      bottomChips: self.bottomChips,
      label: ShowTitleView(title: self.title),
    )

    NavigationLink(value: AppRoute.show(id: self.id, title: self.title)) {
      card
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
    .showCardContextMenu(preview: card) {
      ShowDetailsMenuButton(showID: self.id, title: self.title)
    }
  }
}
