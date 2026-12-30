import IchimeAuthSession
import SwiftData
import SwiftUI

@MainActor @propertyWrapper
public struct MyListEntriesQuery: DynamicProperty {
  // MARK: SwiftUI Properties

  @Environment(AuthSession.self) private var authSession
  @Query private var records: [MyListRecord]

  // MARK: Computed Properties

  public var wrappedValue: [Int: MyListEntry] {
    var entries: [Int: MyListEntry] = [:]
    for record in self.currentUserRecords {
      entries[record.showID] = record.entry
    }
    return entries
  }

  public var projectedValue: Self { self }

  public var result: Result<[MyListEntry], any Error> {
    let records = self.currentUserRecords
    if let error = self._records.fetchError {
      return .failure(error)
    }

    return .success(records.map(\.entry))
  }

  private var currentUserRecords: [MyListRecord] {
    guard let userID = self.authSession.currentUser?.id else { return [] }

    return self.records.filter { $0.userID == userID }
  }

  // MARK: Lifecycle

  public init() {}
}
