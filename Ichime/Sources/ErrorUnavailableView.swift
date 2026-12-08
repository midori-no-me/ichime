import Foundation
import OpenAPIRuntime
import SwiftUI

struct ErrorUnavailableView<Actions: View>: View {
  // MARK: Properties

  private let title: String
  private let failureReason: String?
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
        title: error.errorDescription ?? String(localized: "Ошибка"),
        failureReason: error.failureReason,
        actions: actions(),
      )
    }
  }

  init(_ error: NSError, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    self.init(title: error.localizedDescription, failureReason: error.localizedFailureReason, actions: actions())
  }

  init(_ error: ClientError, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    self.init(error.underlyingError, actions: actions)
  }

  private init(title: String, failureReason: String?, actions: Actions) {
    self.title = title
    self.failureReason = failureReason
    self.actions = actions
  }

  // MARK: Content Properties

  var body: some View {
    HStack(alignment: .top, spacing: 18) {
      Image(systemName: "exclamationmark.triangle")
        .font(.title)
        .fontWeight(.semibold)
        .foregroundStyle(.secondary)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 8) {
        Text(verbatim: self.title)
          .font(.title3)
          .fontWeight(.semibold)

        if let failureReason = self.failureReason {
          Text(verbatim: failureReason)
            .foregroundStyle(.secondary)
        }

        self.actions
      }
    }
  }
}

#Preview {
  ErrorUnavailableView(URLError(.notConnectedToInternet))
    .padding()
}
