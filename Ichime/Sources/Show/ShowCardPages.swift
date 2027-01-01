import OrderedCollections
import SwiftUI

@MainActor
@Observable
final class ShowCardPages<Item: Hashable & Sendable, Cursor> {
  // MARK: Nested Types

  enum LoadState {
    case loading
    case loaded(items: OrderedSet<Item>, nextCursor: Cursor?)
    case failed(any Error)
  }

  typealias LoadPage = @MainActor (Cursor) async throws -> (items: [Item], nextCursor: Cursor?)

  // MARK: Properties

  private(set) var state: LoadState = .loading

  @ObservationIgnored private var nextPageRequest: UUID?
  @ObservationIgnored private var isReloading = false

  // MARK: Functions

  func reload(from initialCursor: Cursor, using loadPage: LoadPage) async {
    guard !self.isReloading, !Task.isCancelled else { return }

    self.isReloading = true
    defer { self.isReloading = false }

    self.nextPageRequest = nil
    self.state = .loading

    do {
      var page = try await loadPage(initialCursor)
      while page.items.isEmpty, let cursor = page.nextCursor {
        try Task.checkCancellation()
        page = try await loadPage(cursor)
      }
      try Task.checkCancellation()
      withAnimation {
        self.state = .loaded(items: OrderedSet(page.items), nextCursor: page.nextCursor)
      }
    }
    catch {
      guard !Task.isCancelled else { return }

      withAnimation {
        self.state = .failed(error)
      }
    }
  }

  func loadMore(using loadPage: LoadPage) async {
    guard case .loaded(let items, .some(let cursor)) = self.state,
      self.nextPageRequest == nil,
      !Task.isCancelled
    else { return }

    let request = UUID()
    self.nextPageRequest = request
    defer {
      if self.nextPageRequest == request {
        self.nextPageRequest = nil
      }
    }

    var nextCursor: Cursor? = cursor
    var updatedItems = items

    do {
      while let cursor = nextCursor {
        let page = try await loadPage(cursor)
        try Task.checkCancellation()
        guard self.nextPageRequest == request else { return }

        updatedItems.formUnion(page.items)
        nextCursor = page.nextCursor

        if updatedItems.count > items.count || nextCursor == nil {
          withAnimation {
            self.state = .loaded(items: updatedItems, nextCursor: nextCursor)
          }
          return
        }
      }
    }
    catch {
      guard !Task.isCancelled, self.nextPageRequest == request else { return }

      self.state = .loaded(items: items, nextCursor: nextCursor)
    }
  }
}
