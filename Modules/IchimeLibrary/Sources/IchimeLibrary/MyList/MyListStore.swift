import Foundation
import IchimeShow
import SwiftData

@Model
final class MyListRecord {
  #Unique<MyListRecord>([\.userID, \.showID])
  #Index<MyListRecord>([\.userID, \.status])

  // MARK: Properties

  private(set) var userID: Int
  private(set) var showID: Int
  var status = ""
  var episodes = 0
  var title: ShowTitle
  var posterURL: URL?
  var score: Int?
  var addedAt: Date?
  var watchedAt: Date?
  var updatedAt: Date?

  // MARK: Computed Properties

  var entry: MyListEntry {
    MyListEntry(
      id: self.showID,
      title: self.title,
      posterURL: self.posterURL,
      status: MyListStatus(rawValue: self.status),
      episodes: self.episodes,
      score: self.score,
      addedAt: self.addedAt,
      watchedAt: self.watchedAt,
      updatedAt: self.updatedAt,
    )
  }

  // MARK: Lifecycle

  init(userID: Int, entry: MyListEntry) {
    self.userID = userID
    self.showID = entry.id
    self.title = entry.title
    self.update(from: entry)
  }

  // MARK: Functions

  func update(from entry: MyListEntry) {
    self.status = entry.status?.rawValue ?? ""
    self.title = entry.title
    self.posterURL = entry.posterURL
    self.episodes = entry.episodes
    self.score = entry.score
    self.addedAt = entry.addedAt
    self.watchedAt = entry.watchedAt
    self.updatedAt = entry.updatedAt
  }
}

@ModelActor
actor MyListStore {
  // MARK: Static Functions

  static func open() throws -> MyListStore {
    let container = try ModelContainer(for: MyListRecord.self, configurations: ModelConfiguration("MyListEntries"))
    return MyListStore(modelContainer: container)
  }

  // MARK: Functions

  func entry(userID: Int, showID: Int) throws -> MyListEntry? {
    try self.record(userID: userID, showID: showID)?.entry
  }

  func replace(userID: Int, entries: [Int: MyListEntry]) throws {
    try self.write {
      var remaining = entries
      for record in try self.records(userID: userID) {
        if let entry = remaining.removeValue(forKey: record.showID) {
          record.update(from: entry)
        }
        else {
          self.modelContext.delete(record)
        }
      }
      for entry in remaining.values {
        self.modelContext.insert(MyListRecord(userID: userID, entry: entry))
      }
    }
  }

  func update(userID: Int, showID: Int, entry: MyListEntry?) throws {
    try self.write {
      let record = try self.record(userID: userID, showID: showID)

      if let entry {
        if let record {
          record.update(from: entry)
        }
        else {
          self.modelContext.insert(MyListRecord(userID: userID, entry: entry))
        }
      }
      else if let record {
        self.modelContext.delete(record)
      }
    }
  }

  private func write(_ changes: () throws -> Void) throws {
    do {
      try self.modelContext.transaction(block: changes)
    }
    catch {
      self.modelContext.rollback()
      throw error
    }
  }

  private func record(userID: Int, showID: Int) throws -> MyListRecord? {
    var descriptor = FetchDescriptor<MyListRecord>(
      predicate: #Predicate { $0.userID == userID && $0.showID == showID },
    )
    descriptor.fetchLimit = 1
    return try self.modelContext.fetch(descriptor).first
  }

  private func records(userID: Int) throws -> [MyListRecord] {
    let descriptor = FetchDescriptor<MyListRecord>(predicate: #Predicate { $0.userID == userID })
    return try self.modelContext.fetch(descriptor)
  }
}
