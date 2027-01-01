import Foundation
import IchimeAuthSession
import IchimeSettings
import IchimeShow
import IchimeUtils
import ShikimoriKit

@MainActor
public struct ShowDetailsService {
  // MARK: Properties

  private let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  private let shikimoriAuthService: ShikimoriAuthService
  private let showService: ShowService

  // MARK: Lifecycle

  public init(
    shikimoriBaseURLRepository: ShikimoriBaseURLRepository,
    shikimoriAuthService: ShikimoriAuthService,
    showService: ShowService,
  ) {
    self.shikimoriBaseURLRepository = shikimoriBaseURLRepository
    self.shikimoriAuthService = shikimoriAuthService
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

    var metadata: ShikimoriGraphQLClient.Anime?
    if let myAnimeListID = show.myAnimeListID, myAnimeListID > 0 {
      metadata = try? await self.loadMetadata(myAnimeListID: myAnimeListID)
      try Task.checkCancellation()
    }

    return ShowDetails(
      show: show,
      metadata: metadata,
      relatedShowGroups: self.relatedShowGroups(from: metadata?.related ?? []),
    )
  }

  public func loadRelatedShowPreviews(
    myAnimeListIDs: [Int],
    baseURL: URL,
  ) async throws -> [Int: ShowDetails.RelatedShowPreview] {
    let showsByID = try await self.showService.showsByMyAnimeListID(
      Array(Set(myAnimeListIDs)).sorted(),
      baseURL: baseURL,
      fields: [.id, .titles, .posterURL, .smallPosterURL, .kind, .myAnimeListScore, .airingSeason],
    )
    return showsByID.compactMapValues(ShowDetails.RelatedShowPreview.init(show:))
  }

  private func loadMetadata(myAnimeListID: Int) async throws -> ShikimoriGraphQLClient.Anime? {
    let baseURL = self.shikimoriBaseURLRepository.baseURL
    let client = ShikimoriGraphQLClient(
      baseURL: baseURL,
      userAgent: AppInfo.userAgent,
      accessTokenProvider: self.shikimoriAuthService.accessTokenProvider(for: baseURL),
    )
    return try await client.animeMetadata(myAnimeListID: myAnimeListID)
  }

  private func relatedShowGroups(from relations: [ShikimoriGraphQLClient.Anime.Related]) -> [ShowDetails
    .RelatedShowGroup]
  {
    let links = relations.compactMap { relation -> (kind: ShowDetails.RelationKind, malID: Int)? in
      guard let value = relation.anime?.malId, let id = Int(value), id > 0 else { return nil }

      return (ShowDetails.RelationKind(shikimoriKind: relation.relationKind), id)
    }

    let linksByKind = Dictionary(grouping: links, by: \.kind)
    var seenKinds = Set<ShowDetails.RelationKind>()
    let groups = links.compactMap { link -> ShowDetails.RelatedShowGroup? in
      guard seenKinds.insert(link.kind).inserted, let group = linksByKind[link.kind] else { return nil }

      var seenIDs = Set<Int>()
      let myAnimeListIDs = group.map(\.malID).filter { seenIDs.insert($0).inserted }
      return ShowDetails.RelatedShowGroup(relationKind: link.kind, myAnimeListIDs: myAnimeListIDs)
    }
    return groups.sorted { $0.relationKind.displayPriority > $1.relationKind.displayPriority }
  }
}

extension ShowDetails.RelationKind {
  fileprivate init(shikimoriKind: ShikimoriGraphQLClient.Anime.RelationKindEnum) {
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
