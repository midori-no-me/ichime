import IchimeAuthSession
import SwiftData
import SwiftUI

public struct MyListQuery<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(AuthSession.self) private var authSession

  // MARK: Properties

  private let status: MyListStatus?
  private let content: (Result<[MyListEntry], any Error>) -> Content

  // MARK: Lifecycle

  public init(
    status: MyListStatus?,
    @ViewBuilder content: @escaping (Result<[MyListEntry], any Error>) -> Content,
  ) {
    self.status = status
    self.content = content
  }

  // MARK: Content Properties

  public var body: some View {
    if let userID = self.authSession.currentUser?.id {
      MyListRecords(userID: userID, status: self.status, content: self.content)
    }
  }
}

private struct MyListRecords<Content: View>: View {
  // MARK: SwiftUI Properties

  @Query private var records: [MyListRecord]

  // MARK: Properties

  private let content: (Result<[MyListEntry], any Error>) -> Content

  // MARK: Lifecycle

  init(
    userID: Int,
    status: MyListStatus?,
    content: @escaping (Result<[MyListEntry], any Error>) -> Content,
  ) {
    self.content = content

    if let rawStatus = status?.rawValue {
      self._records = Query(filter: #Predicate { $0.userID == userID && $0.status == rawStatus })
    }
    else {
      self._records = Query(filter: #Predicate { $0.userID == userID })
    }
  }

  // MARK: Content Properties

  var body: some View {
    let records = self.records
    if let error = self._records.fetchError {
      self.content(.failure(error))
    }
    else {
      self.content(.success(records.map(\.entry)))
    }
  }
}
