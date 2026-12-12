import Foundation
import OpenAPIRuntime
import SwiftUI

public struct ErrorContentUnavailableView<Actions: View>: View {
  // MARK: Properties

  private let title: String
  private let systemImage: String
  private let description: Text?
  private let actions: Actions

  // MARK: Lifecycle

  init(_ error: any Error, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    if let error = error as? any LocalizedError {
      self.init(error, actions: actions)
    }
    else {
      self.init(error as NSError, actions: actions)
    }
  }

  init(_ error: any LocalizedError, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    if let error = error as? ClientError {
      self.init(error, actions: actions)
    }
    else {
      self.init(
        title: error.errorDescription ?? "Ошибка",
        systemImage: "exclamationmark.triangle",
        description: error.failureReason.map { Text(verbatim: $0) },
        actions: actions(),
      )
    }
  }

  init(_ error: NSError, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    self.init(
      title: error.localizedDescription,
      systemImage: "exclamationmark.triangle",
      description: error.localizedFailureReason.map { Text(verbatim: $0) },
      actions: actions(),
    )
  }

  init(_ error: ClientError, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    self.init(error.underlyingError, actions: actions)
  }

  private init(title: String, systemImage: String, description: Text?, actions: Actions) {
    self.title = title
    self.systemImage = systemImage
    self.description = description
    self.actions = actions
  }

  // MARK: Content Properties

  public var body: some View {
    ContentUnavailableView {
      Label(self.title, systemImage: self.systemImage)
    } description: {
      self.description
    } actions: {
      self.actions
    }
  }
}

#Preview {
  ErrorContentUnavailableView(URLError(.notConnectedToInternet))
    .padding()
}
