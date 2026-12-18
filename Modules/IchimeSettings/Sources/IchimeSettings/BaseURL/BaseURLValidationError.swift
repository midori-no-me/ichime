import Foundation

public enum BaseURLValidationError: LocalizedError {
  case unsupportedScheme
  case missingHost

  // MARK: Computed Properties

  public var errorDescription: String? {
    switch self {
    case .unsupportedScheme:
      .init(localized: "Адрес сайта должен начинаться с http:// или https://.")
    case .missingHost:
      .init(localized: "Укажите имя сайта после http:// или https://.")
    }
  }
}
