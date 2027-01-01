import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import OrderedCollections
import SwiftUI

struct ShowPreviewCard: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(\.preferredTitleLanguageOrder) private var titleLanguages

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

  private var bottomMetadata: [String] {
    var metadata: [String] = []

    let hiddenKind: ShowKind =
      switch self.activeWebsite {
      case .anime365: .tv
      case .hentai365: .ova
      }

    if let kind = self.kind, self.showsDefaultKind || kind != hiddenKind {
      metadata.append(kind.cardLabel)
    }

    if self.showsSeason, let season = self.airingSeason {
      metadata.append(season.cardLabel)
    }

    return metadata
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
    ShowCard.NavigationLink(
      value: AppRoute.show(id: self.id, title: self.title),
      imageURL: self.posterURL,
      smallImageURL: self.smallPosterURL,
      topChip: self.myAnimeListScore.map { ShowScoreFormatter.string(for: $0) },
      bottomMetadata: self.bottomMetadata,
      title: self.title.preferredTitle(using: self.titleLanguages),
    )
    .showCardContextMenu {
      ShowDetailsMenuButton(showID: self.id, title: self.title)
    }
  }
}
