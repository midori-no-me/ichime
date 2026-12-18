import Foundation
import OpenAPIRuntime
import SwiftUI

public struct CompactContentUnavailableView<Actions: View>: View {
  // MARK: Properties

  private let title: Text
  private let systemImage: String
  private let description: Text?
  private let actions: Actions

  #if os(tvOS)
    private let cornerRadius: CGFloat = 24
    private let maxWidth: CGFloat = 800
  #else
    private let cornerRadius: CGFloat = 12
    private let maxWidth: CGFloat = 400
  #endif

  // MARK: Lifecycle

  public init(
    _ title: LocalizedStringKey,
    systemImage: String,
    description: Text? = nil,
    @ViewBuilder actions: () -> Actions = { EmptyView() },
  ) {
    self.init(title: Text(title), systemImage: systemImage, description: description, actions: actions())
  }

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
        title: error.errorDescription.map { Text(verbatim: $0) } ?? Text("Ошибка"),
        systemImage: "exclamationmark.triangle",
        description: error.failureReason.map { Text(verbatim: $0) },
        actions: actions(),
      )
    }
  }

  init(_ error: NSError, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    self.init(
      title: Text(verbatim: error.localizedDescription),
      systemImage: "exclamationmark.triangle",
      description: error.localizedFailureReason.map { Text(verbatim: $0) },
      actions: actions(),
    )
  }

  init(_ error: ClientError, @ViewBuilder actions: () -> Actions = { EmptyView() }) {
    self.init(error.underlyingError, actions: actions)
  }

  private init(title: Text, systemImage: String, description: Text?, actions: Actions) {
    self.title = title
    self.systemImage = systemImage
    self.description = description
    self.actions = actions
  }

  // MARK: Content Properties

  public var body: some View {
    HStack(alignment: .top, spacing: 18) {
      Image(systemName: self.systemImage)
        .font(.title)
        .fontWeight(.semibold)
        .foregroundStyle(.secondary)
        .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: 18) {
        VStack(alignment: .leading, spacing: 8) {
          self.title
            .font(.title3)
            .fontWeight(.semibold)

          if let description = self.description {
            description
              .foregroundStyle(.secondary)
          }
        }

        self.actions
      }
    }
    .frame(maxWidth: self.maxWidth, alignment: .leading)
    .padding()
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(RoundedRectangle(cornerRadius: self.cornerRadius, style: .circular).foregroundStyle(.quinary))
  }
}

#Preview {
  CompactContentUnavailableView(URLError(.notConnectedToInternet))
    .padding()
}
