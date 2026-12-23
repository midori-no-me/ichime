import Foundation
import SwiftUI

public struct ErrorContentUnavailableView<Actions: View>: View {
  // MARK: Properties

  private let title: String
  private let systemImage: String
  private let description: Text?
  private let actions: Actions

  // MARK: Lifecycle

  init(_ error: any Error, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    let presentation = ErrorPresentation(error)
    self.init(
      title: presentation.title,
      systemImage: "exclamationmark.triangle",
      description: presentation.failureReason.map { Text(verbatim: $0) },
      actions: actions(),
    )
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
