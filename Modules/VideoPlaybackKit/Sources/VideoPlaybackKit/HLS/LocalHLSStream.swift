import Foundation
import Network

@MainActor final class LocalHLSStream {
  // MARK: Nested Types

  private enum Response {
    case data(Data, mimeType: String)
    case fragment(MP4Movie.Fragment)
  }

  // MARK: Static Properties

  static let loopback = "127.0.0.1"

  // MARK: Properties

  private let movie: MP4Movie
  private let cache: HLSRangeCache
  private let subtitles: HLSWebVTT?
  private let language: String?
  private let prefix = "/\(UUID().uuidString)/"
  private var listeners: [String: NWListener] = [:]
  private var connections: [ObjectIdentifier: (host: String, connection: NWConnection)] = [:]
  private var stopped = false

  // MARK: Computed Properties

  var hasSubtitles: Bool { self.subtitles != nil }

  private var multivariantPlaylist: Data {
    let subtitleRendition = self.subtitles.map { _ in
      HLSPlaylist.SubtitleRendition(
        groupID: "subs",
        name: String(localized: "Subtitles", bundle: .module),
        language: self.language,
        mediaPlaylistURI: "subtitles.m3u8",
      )
    }
    return HLSPlaylist.multivariantPlaylist(
      bandwidth: self.movie.peakBandwidth,
      codecs: self.movie.codecs,
      mediaPlaylistURI: "media.m3u8",
      subtitleRendition: subtitleRendition,
    )
  }

  // MARK: Lifecycle

  init(movie: MP4Movie, source: MP4RangeSource, subtitles: HLSWebVTT?, language: String? = nil) throws {
    self.cache = try HLSRangeCache(source: source, size: movie.size, mediaRanges: movie.mediaRanges)
    self.movie = movie
    self.subtitles = subtitles
    self.language = language.flatMap { value in
      let normalized = value.replacingOccurrences(of: "_", with: "-")
      return normalized.wholeMatch(of: /[a-zA-Z]{2,3}(?:-[a-zA-Z0-9]{2,8})*/) == nil ? nil : normalized
    }
  }

  // MARK: Static Functions

  private static func header(length: Int, mimeType: String) -> Data {
    Data("HTTP/1.1 200 OK\r\nContent-Type: \(mimeType)\r\nContent-Length: \(length)\r\nConnection: close\r\n\r\n".utf8)
  }

  private static func start(_ listener: NWListener) async throws -> NWEndpoint.Port {
    try await withTaskCancellationHandler {
      try Task.checkCancellation()
      return try await withCheckedThrowingContinuation { continuation in
        listener.stateUpdateHandler = { state in
          Task { @MainActor in
            guard listener.stateUpdateHandler != nil else { return }

            switch state {
            case .ready:
              listener.stateUpdateHandler = nil
              if let port = listener.port {
                continuation.resume(returning: port)
              }
              else {
                continuation.resume(throwing: HLSStreamError.unavailable)
              }
            case .failed(let error), .waiting(let error):
              listener.stateUpdateHandler = nil
              continuation.resume(throwing: error)
            case .cancelled:
              listener.stateUpdateHandler = nil
              continuation.resume(throwing: CancellationError())
            default:
              break
            }
          }
        }
        listener.start(queue: .main)
        if Task.isCancelled { listener.cancel() }
      }
    } onCancel: {
      Task { @MainActor in listener.cancel() }
    }
  }

  // MARK: Functions

  func start(on host: String = LocalHLSStream.loopback) async throws -> URL {
    guard !self.stopped, self.listeners[host] == nil else { throw HLSStreamError.unavailable }

    let parameters = NWParameters.tcp
    parameters.requiredLocalEndpoint = .hostPort(host: NWEndpoint.Host(host), port: .any)
    let listener = try NWListener(using: parameters)
    self.listeners[host] = listener
    listener.newConnectionHandler = { [weak self, weak listener] connection in
      Task { @MainActor in
        guard let self, let listener, self.listeners[host] === listener, self.connections.count < 16 else {
          connection.cancel()
          return
        }

        self.connections[ObjectIdentifier(connection)] = (host, connection)
        connection.start(queue: .main)
        self.receive(on: connection)
      }
    }

    do {
      let port = try await Self.start(listener)
      try Task.checkCancellation()
      guard let url = URL(string: "http://\(host):\(port.rawValue)\(self.prefix)master.m3u8") else {
        throw HLSStreamError.unavailable
      }

      return url
    }
    catch {
      if self.listeners[host] === listener {
        self.stopListening(on: host)
      }
      throw error
    }
  }

  func stopListening(on host: String) {
    self.listeners.removeValue(forKey: host)?.cancel()
    let connections = self.connections.values.filter { $0.host == host }
    for entry in connections { self.close(entry.connection) }
  }

  func stop() {
    self.stopped = true
    for host in Array(self.listeners.keys) { self.stopListening(on: host) }
    Task { [cache] in await cache.stop() }
  }

  private func receive(on connection: NWConnection, request: Data = Data()) {
    connection.receive(minimumIncompleteLength: 1, maximumLength: 8_192) { [weak self] data, _, complete, error in
      Task { @MainActor in
        guard let self, self.connections[ObjectIdentifier(connection)] != nil else { return }
        guard error == nil, let data else {
          self.close(connection)
          return
        }

        let request = request + data
        if request.range(of: Data("\r\n\r\n".utf8)) != nil,
          let end = request.range(of: Data("\r\n".utf8))?.lowerBound
        {
          await self.respond(to: String(decoding: request[..<end], as: UTF8.self), on: connection)
        }
        else if !complete, request.count < 8_192 {
          self.receive(on: connection, request: request)
        }
        else {
          self.close(connection)
        }
      }
    }
  }

  private func respond(to line: String, on connection: NWConnection) async {
    defer { self.close(connection) }
    let fields = line.split(separator: " ")
    guard fields.count == 3, fields[0] == "GET" || fields[0] == "HEAD",
      fields[1].hasPrefix(self.prefix), let response = self.response(for: fields[1].dropFirst(self.prefix.count))
    else {
      _ = try? await self.send(
        Data("HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\nConnection: close\r\n\r\n".utf8),
        on: connection,
      )
      return
    }

    do {
      switch response {
      case .data(let data, let mimeType):
        try await self.send(Self.header(length: data.count, mimeType: mimeType), on: connection)
        if fields[0] == "GET" { try await self.send(data, on: connection) }
      case .fragment(let fragment):
        try await self.send(Self.header(length: fragment.size, mimeType: "video/mp4"), on: connection)
        guard fields[0] == "GET" else { return }

        await self.cache.startPrefetching()
        try await self.send(fragment.header, on: connection)
        for range in fragment.ranges {
          var offset = range.lowerBound
          while offset < range.upperBound, self.connections[ObjectIdentifier(connection)] != nil {
            let data = try await self.cache.read(from: offset, upTo: range.upperBound)
            try await self.send(data, on: connection)
            offset += data.count
          }
        }
      }
    }
    catch {
      return
    }
  }

  private func response(for route: Substring) -> Response? {
    let playlistType = "application/vnd.apple.mpegurl"
    switch route {
    case "master.m3u8":
      return .data(self.multivariantPlaylist, mimeType: playlistType)
    case "media.m3u8":
      return .data(self.mediaPlaylist(subtitles: false), mimeType: playlistType)
    case "subtitles.m3u8" where self.subtitles != nil:
      return .data(self.mediaPlaylist(subtitles: true), mimeType: playlistType)
    case "init.mp4":
      return .data(self.movie.initialization, mimeType: "video/mp4")
    default:
      if route.hasSuffix(".m4s"), let index = Int(route.dropLast(4)), self.movie.segments.indices.contains(index) {
        return .fragment(self.movie.fragment(at: index))
      }
      if route.hasSuffix(".vtt"), let subtitles = self.subtitles,
        let index = Int(route.dropLast(4)), self.movie.segments.indices.contains(index)
      {
        let segment = self.movie.segments[index]
        return .data(subtitles.segment(start: segment.start, duration: segment.duration), mimeType: "text/vtt")
      }
      return nil
    }
  }

  private func mediaPlaylist(subtitles: Bool) -> Data {
    let fileExtension = subtitles ? "vtt" : "m4s"
    let segments = self.movie.segments.enumerated().map { index, segment in
      HLSPlaylist.MediaSegment(duration: segment.duration, uri: "\(index).\(fileExtension)")
    }
    return HLSPlaylist.vodMediaPlaylist(
      segments: segments,
      mediaInitializationSectionURI: subtitles ? nil : "init.mp4",
    )
  }

  private func send(_ data: Data, on connection: NWConnection) async throws {
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
      connection.send(
        content: data,
        completion: .contentProcessed { error in
          if let error {
            continuation.resume(throwing: error)
          }
          else {
            continuation.resume()
          }
        },
      )
    }
  }

  private func close(_ connection: NWConnection) {
    connection.cancel()
    self.connections.removeValue(forKey: ObjectIdentifier(connection))
  }
}
