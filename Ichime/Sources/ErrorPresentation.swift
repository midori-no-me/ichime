import Foundation
import OpenAPIRuntime

struct ErrorPresentation {
  // MARK: Properties

  let title: String
  let failureReason: String?

  // MARK: Lifecycle

  init(_ error: any Error) {
    if let error = error as? ClientError {
      self.init(error.underlyingError)
    }
    else if let error = error as? any LocalizedError {
      self.init(title: error.errorDescription ?? String(localized: "Ошибка"), failureReason: error.failureReason)
    }
    else {
      let error = error as NSError
      self.init(title: error.localizedDescription, failureReason: error.localizedFailureReason)
    }
  }

  private init(title: String, failureReason: String?) {
    self.title = title
    self.failureReason = failureReason
  }
}
