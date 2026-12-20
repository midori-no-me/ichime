import Foundation
import IchimeSettings
import IchimeShow
import ShikimoriKit

@MainActor
public struct ShowDetailsService {
  // MARK: Properties

  private let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  private let showService: ShowService

  // MARK: Lifecycle

  public init(shikimoriBaseURLRepository: ShikimoriBaseURLRepository, showService: ShowService) {
    self.shikimoriBaseURLRepository = shikimoriBaseURLRepository
    self.showService = showService
  }

  // MARK: Functions

  public func load(id: Int, baseURL: URL) async throws -> ShowDetails {
    let show = try await self.showService.get(
      id: id,
      baseURL: baseURL,
      fields: [
        .titles, .posterURL, .smallPosterURL, .descriptions, .kind, .myAnimeListScore, .airingSeason, .year,
        .episodesTotal, .isAiring, .links, .genres, .episodes, .myAnimeListID,
      ],
    )

    var metadata: ShikimoriClient.Anime?
    if let myAnimeListID = show.myAnimeListID, myAnimeListID > 0 {
      let client = ShikimoriClient(baseURL: self.shikimoriBaseURLRepository.baseURL)
      metadata = try? await client.animeMetadata(myAnimeListID: myAnimeListID)
      try Task.checkCancellation()
    }

    let relatedShowGroups = try? await self.loadRelatedShowGroups(
      metadata?.related ?? [],
      baseURL: baseURL,
    )
    try Task.checkCancellation()

    return ShowDetails(show: show, metadata: metadata, relatedShowGroups: relatedShowGroups ?? [])
  }

  private func loadRelatedShowGroups(
    _ relations: [ShikimoriClient.Anime.Related],
    baseURL: URL,
  ) async throws -> [ShowDetails.RelatedShowGroup] {
    let links = relations.compactMap { relation -> (kind: ShowDetails.RelationKind, malID: Int)? in
      guard let value = relation.anime?.malId, let id = Int(value), id > 0 else { return nil }
      return (ShowDetails.RelationKind(shikimoriKind: relation.relationKind), id)
    }
    let showsByID = try await self.showService.showsByMyAnimeListID(
      Array(Set(links.map(\.malID))).sorted(),
      baseURL: baseURL,
      fields: [.id, .titles, .posterURL, .kind, .myAnimeListScore, .airingSeason],
    )

    let linksByKind = Dictionary(grouping: links, by: \.kind)
    var seenKinds = Set<ShowDetails.RelationKind>()
    let groups = links.compactMap { link -> ShowDetails.RelatedShowGroup? in
      guard seenKinds.insert(link.kind).inserted, let group = linksByKind[link.kind] else { return nil }

      var seenShows = Set<Int>()
      let shows = group.compactMap { entry -> ShowDetails.RelatedShowPreview? in
        guard let show = showsByID[entry.malID],
          let preview = ShowDetails.RelatedShowPreview(show: show),
          seenShows.insert(preview.id).inserted
        else { return nil }

        return preview
      }
      return shows.isEmpty ? nil : ShowDetails.RelatedShowGroup(relationKind: link.kind, shows: shows)
    }
    return groups.sorted { $0.relationKind.displayPriority > $1.relationKind.displayPriority }
  }
}

extension ShowDetails.RelationKind {
  fileprivate init(shikimoriKind: ShikimoriClient.Anime.RelationKindEnum) {
    self =
      switch shikimoriKind {
      case .adaptation: .adaptation
      case .alternativeSetting: .alternativeSetting
      case .alternativeVersion: .alternativeVersion
      case .character: .character
      case .fullStory: .fullStory
      case .other: .other
      case .parentStory: .parentStory
      case .prequel: .prequel
      case .sequel: .sequel
      case .sideStory: .sideStory
      case .spinOff: .spinOff
      case .summary: .summary
      case .unrecognized(let value): .unrecognized(value)
      }
  }
}
