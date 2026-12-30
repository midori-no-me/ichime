import Foundation

actor HLSRangeCache {
  // MARK: Nested Types

  private struct Block {
    let url: URL
    var lastRead: Int
  }

  // MARK: Static Properties

  private static let blockSize = 2 * 1_024 * 1_024
  private static let diskReserve = 1_024 * 1_024 * 1_024
  private static let maximumCacheBytes = 8 * 1_024 * 1_024 * 1_024
  private static let root: URL = {
    let appName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "VideoPlaybackKit"
    let directory = FileManager.default.temporaryDirectory.appending(
      component: "\(appName)HLS",
      directoryHint: .isDirectory,
    )
    try? FileManager.default.removeItem(at: directory)
    return directory
  }()

  // MARK: Properties

  private let source: MP4RangeSource
  private let size: Int
  private let mediaRanges: [Range<Int>]
  private let directory: URL?
  private let maximumBlocks: Int
  private var blocks: [Int: Block] = [:]
  private var downloads: [Int: Task<URL, any Error>] = [:]
  private var prefetchTask: Task<Void, Never>?
  private var accessCount = 0
  private var stopped = false

  // MARK: Computed Properties

  private var hasDiskSpace: Bool {
    guard let directory else { return false }

    let available = try? directory.resourceValues(forKeys: [.volumeAvailableCapacityKey]).volumeAvailableCapacity
    return (available ?? 0) >= Self.diskReserve + Self.blockSize
  }

  // MARK: Lifecycle

  init(source: MP4RangeSource, size: Int, mediaRanges: [Range<Int>]) throws {
    self.source = source
    self.size = size
    self.mediaRanges = mediaRanges
    if source.isLocal {
      self.maximumBlocks = 0
      self.directory = nil
    }
    else {
      let temporary = FileManager.default.temporaryDirectory
      let available = try temporary.resourceValues(forKeys: [.volumeAvailableCapacityKey]).volumeAvailableCapacity ?? 0
      let budget = min(available - Self.diskReserve, Self.maximumCacheBytes)
      guard budget >= 8 * Self.blockSize else { throw HLSStreamError.unavailable }

      self.maximumBlocks = budget / Self.blockSize
      let directory = Self.root.appending(path: UUID().uuidString, directoryHint: .isDirectory)
      self.directory = directory
      try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
  }

  deinit {
    if let directory { try? FileManager.default.removeItem(at: directory) }
  }

  // MARK: Functions

  func startPrefetching() {
    guard !self.source.isLocal, self.prefetchTask == nil, !self.stopped else { return }

    self.prefetchTask = Task { [weak self, mediaRanges] in
      for range in mediaRanges {
        let first = range.lowerBound / Self.blockSize
        let last = (range.upperBound - 1) / Self.blockSize
        for index in first...last {
          guard !Task.isCancelled, let self, await self.prefetchBlock(index) else { return }
        }
      }
    }
  }

  func read(from offset: Int, upTo limit: Int) async throws -> Data {
    guard !self.stopped else { throw CancellationError() }

    if self.source.isLocal {
      return try await self.source.read(offset..<min(limit, offset + 128 * 1_024)).data
    }
    let index = offset / Self.blockSize
    let blockStart = index * Self.blockSize
    let count = min(limit - offset, blockStart + Self.blockSize - offset, 128 * 1_024)
    guard count > 0 else { throw HLSStreamError.invalidRange }

    try await self.fetchBlock(index)
    guard let block = self.blocks[index], !self.stopped else { throw HLSStreamError.unavailable }

    self.accessCount += 1
    self.blocks[index]?.lastRead = self.accessCount

    let file = try FileHandle(forReadingFrom: block.url)
    defer { try? file.close() }
    try file.seek(toOffset: UInt64(offset - blockStart))
    guard let data = try file.read(upToCount: count), data.count == count else {
      throw HLSStreamError.invalidRange
    }

    return data
  }

  func stop() {
    self.stopped = true
    self.prefetchTask?.cancel()
    self.prefetchTask = nil
    for download in self.downloads.values { download.cancel() }
    self.downloads.removeAll()
    self.blocks.removeAll()
    if let directory { try? FileManager.default.removeItem(at: directory) }
  }

  private func prefetchBlock(_ index: Int) async -> Bool {
    guard !self.stopped, index * Self.blockSize < self.size else { return false }

    if self.blocks[index] != nil { return true }
    guard self.blocks.count + self.downloads.count < self.maximumBlocks, self.hasDiskSpace else { return false }

    do {
      try await self.fetchBlock(index)
      return true
    }
    catch {
      return false
    }
  }

  private func fetchBlock(_ index: Int) async throws {
    guard !self.stopped, let directory else { throw CancellationError() }

    if self.blocks[index] != nil { return }

    let download: Task<URL, any Error>
    if let current = self.downloads[index] {
      download = current
    }
    else {
      if self.blocks.count + self.downloads.count >= self.maximumBlocks || !self.hasDiskSpace {
        guard let oldest = self.blocks.min(by: { $0.value.lastRead < $1.value.lastRead }) else {
          throw HLSStreamError.unavailable
        }

        try FileManager.default.removeItem(at: oldest.value.url)
        self.blocks.removeValue(forKey: oldest.key)
      }
      guard self.hasDiskSpace else { throw HLSStreamError.unavailable }

      let start = index * Self.blockSize
      guard start < self.size else { throw HLSStreamError.invalidRange }

      let range = start..<min(self.size, start + Self.blockSize)
      let file = directory.appending(path: String(index))
      download = Task { [source = self.source, size = self.size] in
        let response = try await source.download(range, size: size)
        defer { try? FileManager.default.removeItem(at: response.file) }
        try Task.checkCancellation()
        try FileManager.default.moveItem(at: response.file, to: file)
        return file
      }
      self.downloads[index] = download
    }

    do {
      let file = try await download.value
      guard !self.stopped else { throw CancellationError() }

      if self.blocks[index] == nil {
        self.accessCount += 1
        self.blocks[index] = Block(url: file, lastRead: self.accessCount)
      }
      self.downloads[index] = nil
    }
    catch {
      self.downloads[index] = nil
      throw error
    }
  }
}
