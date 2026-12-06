import Foundation

public enum BaseURL {
  public static func parse(_ text: String) throws -> URL {
    let url = try URL(text.trimmingCharacters(in: .whitespacesAndNewlines), strategy: .url)

    guard let scheme = url.scheme?.lowercased(), ["http", "https"].contains(scheme) else {
      throw BaseURLValidationError.unsupportedScheme
    }

    guard url.host() != nil else {
      throw BaseURLValidationError.missingHost
    }

    return url
  }
}
