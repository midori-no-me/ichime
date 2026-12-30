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

  private var currentUserRecords: [MyListRecord] {
    guard let userID = self.authSession.currentUser?.id else { return [] }

    return self.records.filter { $0.userID == userID }
  }

  // MARK: Lifecycle

  public init() {}

  // MARK: Functions

  public func result(status: MyListStatus?) -> Result<[MyListEntry], any Error> {
    let records = self.currentUserRecords
    if let error = self._records.fetchError {
      return .failure(error)
    }

    let matchingRecords = status.map { status in records.filter { $0.status == status.rawValue } } ?? records
    return .success(matchingRecords.map(\.entry))
  }
}
