import Foundation
import IchimeShow
import SwiftData

@Model
public final class MyListRecord {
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
