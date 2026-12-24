import Foundation

public func translationEmbedURL(baseURL: URL, translationID: Int) -> URL {
  baseURL
    .appendingPathComponent("translations", isDirectory: true)
    .appendingPathComponent("embed", isDirectory: true)
    .appendingPathComponent(String(translationID), isDirectory: false)
}
