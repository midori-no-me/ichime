import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeSettings
import IchimeUtils
import Observation
import SwiftData

@Observable @MainActor
public final class MyShowList {
  // MARK: Nested Types

  private enum LoadError: LocalizedError {
    case authenticationRequired
    case unexpectedStatus(Int)

    // MARK: Computed Properties

    var errorDescription: String? {
      switch self {
      case .authenticationRequired:
        String(localized: "Требуется авторизация.")
      case .unexpectedStatus(let code):
        String(localized: "Anime 365 вернул неожиданный статус-код: \(code).")
      }
    }
  }

  private struct Session: Hashable {
    // periphery:ignore - Read by synthesized Equatable.
    let id: UUID
    let userID: Int
  }

  // MARK: Properties

  public private(set) var modelContainerResult: Result<ModelContainer, any Error>?

  private let authSession: AuthSession
  private let anime365BaseURLRepository: Anime365BaseURLRepository
  private let store = Task.detached(priority: .utility) { try MyListStore.open() }

  private var syncSession: Session?
  private var fullSync: Task<Void, any Error>?
  private var lastFullSyncAt: ContinuousClock.Instant?
  @ObservationIgnored private var titleSyncs: [Int: Task<Void, Never>] = [:]

  // MARK: Computed Properties

  private var client: Client {
    Client.anime365(baseURL: self.anime365BaseURLRepository.baseURL, userAgent: AppInfo.userAgent)
  }

  private var session: Session? {
    self.authSession.currentUser.map { Session(id: self.authSession.sessionID, userID: $0.id) }
  }

  // MARK: Lifecycle

  public init(anime365BaseURLRepository: Anime365BaseURLRepository, authSession: AuthSession) {
    self.anime365BaseURLRepository = anime365BaseURLRepository
    self.authSession = authSession

    Task { [weak self, store = self.store] in
      let result = await store.result
      self?.modelContainerResult = result.map(\.modelContainer)
    }
  }

  // MARK: Static Functions

  @concurrent private static func fetchAll(
    client: Client,
    token: String,
  ) async throws -> [Int: MyListEntry] {
    let limit = 100
    var offset = 0
    var entries: [Int: MyListEntry] = [:]

    while true {
      try Task.checkCancellation()
      switch try await client.listMyAnime(query: .init(accessToken: token, limit: limit, offset: offset)) {
      case .ok(let response):
        let page = try response.body.json.data
        for response in page {
          let entry = MyListEntry(response)
          entries[entry.id] = entry
        }
        if page.count < limit {
          return entries
        }
        offset += page.count
      case .forbidden:
        throw LoadError.authenticationRequired
      case .undocumented(let statusCode, _):
        throw LoadError.unexpectedStatus(statusCode)
      }
    }
  }

  // MARK: Functions

  public func entry(showID: Int) async throws -> MyListEntry? {
    guard let session = self.session else { return nil }

    let entry = try await self.store.value.entry(userID: session.userID, showID: showID)
    return self.session == session ? entry : nil
  }

  public func syncIfStale() async {
    if self.syncSession == self.session, let lastFullSyncAt = self.lastFullSyncAt,
      lastFullSyncAt.duration(to: .now) < .seconds(60)
    {
      return
    }

    try? await self.sync()
  }

  public func sync() async throws {
    let currentSession = self.session
    self.prepare(for: currentSession)
    guard let session = currentSession, let token = self.authSession.accessToken else { return }

    if let fullSync = self.fullSync {
      return try await fullSync.value
    }

    let client = self.client
    // Later lookups wait for this sync, which waits for earlier lookups.
    let pendingTitles = Array(self.titleSyncs.values)
    let job = Task(priority: .utility) {
      defer {
        if self.syncSession == session {
          self.fullSync = nil
        }
      }
      for pendingTitle in pendingTitles {
        await pendingTitle.value
      }

      guard self.session == session else { return }
      let entries = try await Self.fetchAll(client: client, token: token)
      let store = try await self.store.value
      guard self.session == session else { return }
      try await store.replace(userID: session.userID, entries: entries)
      guard self.session == session else { return }

      self.lastFullSyncAt = .now
    }
    self.fullSync = job
    try await job.value
  }

  public func sync(showID: Int) async {
    guard let session = self.session, let token = self.authSession.accessToken else { return }
    self.prepare(for: session)
    if let pendingTitle = self.titleSyncs[showID] {
      return await pendingTitle.value
    }

    let client = self.client
    let pendingFullSync = self.fullSync
    let job = Task(priority: .utility) {
      defer {
        if self.syncSession == session {
          self.titleSyncs[showID] = nil
        }
      }

      _ = await pendingFullSync?.result
      guard self.session == session else { return }
      do {
        let entry: MyListEntry?
        switch try await client.getMyAnimeEntry(path: .init(seriesId: showID), query: .init(accessToken: token)) {
        case .ok(let response):
          entry = MyListEntry(try response.body.json.data)
        case .notFound:
          entry = nil
        case .forbidden, .undocumented:
          return
        }

        let store = try await self.store.value
        guard self.session == session else { return }
        try await store.update(userID: session.userID, showID: showID, entry: entry)
      }
      catch {
        // A failed background lookup leaves the cached entry available.
      }
    }
    self.titleSyncs[showID] = job
    await job.value
  }

  private func prepare(for session: Session?) {
    guard self.syncSession != session else { return }
    self.fullSync?.cancel()
    self.titleSyncs.values.forEach { $0.cancel() }
    self.fullSync = nil
    self.titleSyncs.removeAll()
    self.lastFullSyncAt = nil
    self.syncSession = session
  }
}
