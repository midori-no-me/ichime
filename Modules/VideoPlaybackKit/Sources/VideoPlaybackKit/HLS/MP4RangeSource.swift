import Foundation

final class MP4RangeSource: Sendable {
  // MARK: Nested Types

  private final class DownloadLimit: NSObject, URLSessionDownloadDelegate {
    // MARK: Properties

    let count: Int
    let expectedStatus: Int

    // MARK: Lifecycle

    init(count: Int, expectedStatus: Int) {
      self.count = count
      self.expectedStatus = expectedStatus
    }

    // MARK: Functions

    func urlSession(_: URLSession, downloadTask _: URLSessionDownloadTask, didFinishDownloadingTo _: URL) {}

    func urlSession(
      _: URLSession,
      downloadTask: URLSessionDownloadTask,
      didWriteData _: Int64,
      totalBytesWritten: Int64,
      totalBytesExpectedToWrite: Int64,
    ) {
      if (downloadTask.response as? HTTPURLResponse)?.statusCode != self.expectedStatus
        || totalBytesWritten > self.count || totalBytesExpectedToWrite > self.count
      {
        downloadTask.cancel()
      }
    }
  }

  // MARK: Properties

  private let url: URL
  private let urlSession: URLSession

  // MARK: Computed Properties

  var isLocal: Bool { self.url.isFileURL }

  // MARK: Lifecycle

  init(url: URL, urlSession: URLSession) {
    self.url = url
    self.urlSession = urlSession
  }

  // MARK: Static Functions

  static func subtitleData(from url: URL, urlSession: URLSession) async throws -> Data {
    let limit = 4 * 1_024 * 1_024
    if url.isFileURL {
      guard let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= limit else {
        throw HLSStreamError.unavailable
      }

      return try Data(contentsOf: url)
    }

    let request = URLRequest(url: url, timeoutInterval: 8)
    let (file, response) = try await urlSession.download(
      for: request,
      delegate: DownloadLimit(count: limit, expectedStatus: 200),
    )
    defer { try? FileManager.default.removeItem(at: file) }
    guard let http = response as? HTTPURLResponse, http.statusCode == 200,
      let size = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= limit
    else { throw HLSStreamError.unavailable }

    return try Data(contentsOf: file)
  }

  // MARK: Functions

  func download(_ range: Range<Int>, size: Int? = nil) async throws -> (file: URL, size: Int) {
    var request = URLRequest(url: self.url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
    request.setValue("bytes=\(range.lowerBound)-\(range.upperBound - 1)", forHTTPHeaderField: "Range")
    request.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
    let (file, response) = try await self.urlSession.download(
      for: request,
      delegate: DownloadLimit(count: range.count, expectedStatus: 206),
    )
    do {
      let prefix = "bytes \(range.lowerBound)-\(range.upperBound - 1)/"
      guard let http = response as? HTTPURLResponse, http.statusCode == 206,
        let header = http.value(forHTTPHeaderField: "Content-Range"), header.hasPrefix(prefix),
        let total = Int(header.dropFirst(prefix.count)), total >= range.upperBound,
        size == nil || size == total,
        try file.resourceValues(forKeys: [.fileSizeKey]).fileSize == range.count
      else { throw HLSStreamError.invalidRange }

      return (file, total)
    }
    catch {
      try? FileManager.default.removeItem(at: file)
      throw error
    }
  }

  func read(_ range: Range<Int>) async throws -> (data: Data, size: Int) {
    if self.isLocal {
      guard let size = try self.url.resourceValues(forKeys: [.fileSizeKey]).fileSize,
        range.lowerBound >= 0, range.upperBound <= size
      else { throw HLSStreamError.invalidRange }

      let handle = try FileHandle(forReadingFrom: self.url)
      defer { try? handle.close() }
      try handle.seek(toOffset: UInt64(range.lowerBound))
      guard let data = try handle.read(upToCount: range.count), data.count == range.count else {
        throw HLSStreamError.invalidRange
      }

      return (data, size)
    }

    let response = try await self.download(range)
    defer { try? FileManager.default.removeItem(at: response.file) }
    return (try Data(contentsOf: response.file), response.size)
  }
}
