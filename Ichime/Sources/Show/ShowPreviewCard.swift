import IchimeCore
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct ShowPreviewCard: View {
  // MARK: Properties

  private let id: Int
  private let title: ShowTitle
  private let posterURL: URL?
  private let kind: ShowKind?
  private let myAnimeListScore: Double?
  private let airingSeason: AiringSeason?
  private let website: Website
  private let showDetailsService: ShowDetailsService
  private let episodeTranslationService: EpisodeTranslationService
  private let catalogService: CatalogService
  private let showsSeason: Bool
  private let showsDefaultKind: Bool

  // MARK: Computed Properties

  private var bottomChips: [String] {
    var chips: [String] = []

    let hiddenKind: ShowKind =
      switch self.website {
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
    website: Website,
    showDetailsService: ShowDetailsService,
    episodeTranslationService: EpisodeTranslationService,
    catalogService: CatalogService,
    showsSeason: Bool = true,
  ) {
    self.id = show.id
    self.title = show.title
    self.posterURL = show.posterURL
    self.kind = show.kind
    self.myAnimeListScore = show.myAnimeListScore
    self.airingSeason = show.airingSeason
    self.website = website
    self.showDetailsService = showDetailsService
    self.episodeTranslationService = episodeTranslationService
    self.catalogService = catalogService
    self.showsSeason = showsSeason
    self.showsDefaultKind = false
  }

  init(
    show: ShowDetails.RelatedShowPreview,
    website: Website,
    showDetailsService: ShowDetailsService,
    episodeTranslationService: EpisodeTranslationService,
    catalogService: CatalogService,
  ) {
    self.id = show.id
    self.title = show.title
    self.posterURL = show.posterURL
    self.kind = show.kind
    self.myAnimeListScore = show.myAnimeListScore
    self.airingSeason = show.airingSeason
    self.website = website
    self.showDetailsService = showDetailsService
    self.episodeTranslationService = episodeTranslationService
    self.catalogService = catalogService
    self.showsSeason = true
    self.showsDefaultKind = true
  }

  // MARK: Content Properties

  var body: some View {
    NavigationLink {
      ShowDetailView(
        service: self.showDetailsService,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.catalogService,
        showID: self.id,
        title: self.title,
        website: self.website,
      )
    } label: {
      ShowCard(
        imageURL: self.posterURL,
        topChips: self.myAnimeListScore.map { [ShowScoreFormatter.string(for: $0)] } ?? [],
        bottomChips: self.bottomChips,
        label: ShowTitleView(title: self.title),
      )
    }
    #if os(tvOS)
      .buttonStyle(.borderless)
    #else
      .buttonStyle(.plain)
    #endif
  }
}
