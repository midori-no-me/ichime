import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeSettings
import IchimeUtils
import Observation
import SwiftData

@Observable @MainActor
public final class MyListSyncService {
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

  private let authSession: AuthSession
  private let anime365BaseURLRepository: Anime365BaseURLRepository
  private var storage: Result<ModelContext, any Error>?

  private var syncSession: Session?
  private var fullSync: Task<Void, any Error>?
  private var lastFullSyncAt: ContinuousClock.Instant?
  @ObservationIgnored private var titleSyncs: [Int: Task<Void, Never>] = [:]

  // MARK: Computed Properties

  public var isStorageReady: Bool {
    if case .success = self.storage {
      true
    }
    else {
      false
    }
  }

  public var storageError: (any Error)? {
    if case .failure(let error) = self.storage {
      error
    }
    else {
      nil
    }
  }

  public var isSyncing: Bool {
    self.fullSync != nil && self.syncSession == self.session
  }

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

  public func setUpStorage(_ result: Result<ModelContainer, any Error>) {
    guard self.storage == nil else { return }

    self.storage = result.map(\.mainContext)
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
    guard let session = currentSession, let token = self.authSession.accessToken, let storage = self.storage else {
      return
    }

    if let fullSync = self.fullSync {
      return try await fullSync.value
    }

    let modelContext = try storage.get()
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
      guard self.session == session else { return }

      try self.replaceEntries(entries, userID: session.userID, in: modelContext)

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

    guard let modelContext = try? self.storage?.get() else { return }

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

        guard self.session == session else { return }

        try self.updateEntry(entry, userID: session.userID, showID: showID, in: modelContext)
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

  private func replaceEntries(_ entries: [Int: MyListEntry], userID: Int, in modelContext: ModelContext) throws {
    try self.write(in: modelContext) {
      let descriptor = FetchDescriptor<MyListRecord>(predicate: #Predicate { $0.userID == userID })
      var remaining = entries
      for record in try modelContext.fetch(descriptor) {
        if let entry = remaining.removeValue(forKey: record.showID) {
          record.update(from: entry)
        }
        else {
          modelContext.delete(record)
        }
      }
      for entry in remaining.values {
        modelContext.insert(MyListRecord(userID: userID, entry: entry))
      }
    }
  }

  private func updateEntry(_ entry: MyListEntry?, userID: Int, showID: Int, in modelContext: ModelContext) throws {
    try self.write(in: modelContext) {
      var descriptor = FetchDescriptor<MyListRecord>(
        predicate: #Predicate { $0.userID == userID && $0.showID == showID }
      )
      descriptor.fetchLimit = 1
      let record = try modelContext.fetch(descriptor).first

      if let entry {
        if let record {
          record.update(from: entry)
        }
        else {
          modelContext.insert(MyListRecord(userID: userID, entry: entry))
        }
      }
      else if let record {
        modelContext.delete(record)
      }
    }
  }

  private func write(in modelContext: ModelContext, _ changes: () throws -> Void) throws {
    do {
      try modelContext.transaction(block: changes)
    }
    catch {
      modelContext.rollback()
      throw error
    }
  }
}
