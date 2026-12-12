import Foundation

public func seriesWebsiteURL(baseURL: URL, showID: Int) -> URL {
  baseURL
    .appendingPathComponent("catalog", isDirectory: true)
    .appendingPathComponent(String(showID), isDirectory: false)
}
