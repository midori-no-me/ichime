import Foundation
import Network
import UIKit

/// Downloads external subtitles and serves them uncompressed over loopback for Infuse.
///
/// Anime 365 can serve ASS subtitles with HTTP gzip compression, which prevents Infuse from displaying them.
/// The local URL includes a file extension, and the response supplies the matching MIME type.
/// A short background task keeps the server available while Infuse fetches the file after the app switch.
@MainActor final class InfuseSubtitleServer {
  // MARK: Nested Types

  enum SubtitleFormat: String {
    case ass
    case ssa
    case vtt
    case webvtt
    case srt

    // MARK: Computed Properties

    var mimeType: String {
      switch self {
      case .ass, .ssa: "text/x-ssa"
      case .vtt, .webvtt: "text/vtt"
      case .srt: "application/x-subrip"
      }
    }
  }

  // MARK: Static Properties

  private static let host = "127.0.0.1"
  private static let maximumHeaderLength = 8_192

  // MARK: Properties

  private let listener: NWListener
  private let subtitle: Data
  private let mimeType: String
  private let endpoint: URL
  private var connections: [ObjectIdentifier: NWConnection] = [:]
  private var stopTask: Task<Void, Never>?
  private var backgroundTask: UIBackgroundTaskIdentifier = .invalid

  // MARK: Lifecycle

  private init(subtitle: Data, translationName: String, format: SubtitleFormat) throws {
    let parameters = NWParameters.tcp
    parameters.requiredLocalEndpoint = .hostPort(host: .init(Self.host), port: .any)
    self.listener = try NWListener(using: parameters)
    self.subtitle = subtitle
    self.mimeType = format.mimeType
    self.endpoint = URL(string: "http://\(Self.host)")!
      .appending(component: UUID().uuidString)
      .appending(component: "\(translationName).\(format.rawValue)")
  }

  // MARK: Static Functions

  static func serve(
    sourceURL: URL,
    translationName: String,
    fallbackFormat: SubtitleFormat,
  ) async throws -> (server: InfuseSubtitleServer, url: URL) {
    let (data, response) = try await URLSession.shared.data(from: sourceURL)
    guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else {
      throw URLError(.badServerResponse)
    }

    // URLSession decodes the HTTP content encoding before handing us the subtitle bytes.
    guard !data.isEmpty, !data.starts(with: [0x1F, 0x8B]), response.mimeType != "text/html" else {
      throw URLError(.cannotDecodeContentData)
    }

    let format = SubtitleFormat(rawValue: sourceURL.pathExtension.lowercased()) ?? fallbackFormat
    let server = try InfuseSubtitleServer(subtitle: data, translationName: translationName, format: format)
    let url = try await server.start()
    if Task.isCancelled {
      server.stop()
      throw CancellationError()
    }
    server.keepAlive()
    return (server, url)
  }

  // MARK: Functions

  func stop() {
    self.stopTask?.cancel()
    self.stopTask = nil
    self.listener.newConnectionHandler = nil
    self.listener.cancel()
    for connection in self.connections.values {
      connection.cancel()
    }
    self.connections.removeAll()

    if self.backgroundTask != .invalid {
      UIApplication.shared.endBackgroundTask(self.backgroundTask)
      self.backgroundTask = .invalid
    }
  }

  private func start() async throws -> URL {
    self.listener.newConnectionHandler = { [weak self] connection in
      Task { @MainActor in
        guard let self, self.listener.newConnectionHandler != nil else {
          connection.cancel()
          return
        }

        self.connections[ObjectIdentifier(connection)] = connection
        connection.start(queue: .main)
        self.receive(on: connection)
      }
    }

    return try await withCheckedThrowingContinuation { continuation in
      self.listener.stateUpdateHandler = { [weak self] state in
        Task { @MainActor in
          guard let self, self.listener.stateUpdateHandler != nil else { return }

          switch state {
          case .ready:
            self.listener.stateUpdateHandler = nil
            guard let port = self.listener.port,
              var components = URLComponents(url: self.endpoint, resolvingAgainstBaseURL: false)
            else {
              self.stop()
              continuation.resume(throwing: URLError(.cannotConnectToHost))
              return
            }

            components.port = Int(port.rawValue)
            if let url = components.url {
              continuation.resume(returning: url)
            }
            else {
              self.stop()
              continuation.resume(throwing: URLError(.cannotConnectToHost))
            }
          case .waiting(let error), .failed(let error):
            self.listener.stateUpdateHandler = nil
            self.stop()
            continuation.resume(throwing: error)
          case .cancelled:
            self.listener.stateUpdateHandler = nil
            continuation.resume(throwing: CancellationError())
          default:
            break
          }
        }
      }
      self.listener.start(queue: .main)
    }
  }

  private func keepAlive() {
    self.backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "Infuse subtitles") {
      [weak self] in
      Task { @MainActor in self?.stop() }
    }
    self.stopTask = Task {
      try? await Task.sleep(for: .seconds(30))
      guard !Task.isCancelled else { return }

      self.stop()
    }
  }

  private func receive(on connection: NWConnection, request: Data = Data()) {
    connection.receive(minimumIncompleteLength: 1, maximumLength: Self.maximumHeaderLength) {
      [weak self] data, _, isComplete, error in
      Task { @MainActor in
        guard let self, self.connections[ObjectIdentifier(connection)] != nil else { return }
        guard let data, error == nil else {
          self.close(connection)
          return
        }

        let request = request + data
        if request.range(of: Data("\r\n\r\n".utf8)) != nil,
          let lineEnd = request.range(of: Data("\r\n".utf8))?.lowerBound
        {
          let line = String(decoding: request[..<lineEnd], as: UTF8.self)
          self.respond(to: line, on: connection)
        }
        else if !isComplete, request.count < Self.maximumHeaderLength {
          self.receive(on: connection, request: request)
        }
        else {
          self.close(connection)
        }
      }
    }
  }

  private func respond(to line: String, on connection: NWConnection) {
    let request = line.split(separator: " ")
    let found =
      request.count == 3 && request[1] == self.endpoint.path(percentEncoded: true)
      && (request[0] == "GET" || request[0] == "HEAD")
    let status = found ? "200 OK" : "404 Not Found"
    let length = found ? self.subtitle.count : 0
    var response = Data(
      "HTTP/1.1 \(status)\r\nContent-Type: \(self.mimeType)\r\nContent-Length: \(length)\r\nConnection: close\r\n\r\n"
        .utf8
    )
    if found, request[0] == "GET" {
      response.append(self.subtitle)
    }

    connection.send(
      content: response,
      contentContext: .finalMessage,
      completion: .contentProcessed { [weak self] _ in
        Task { @MainActor in self?.close(connection) }
      },
    )
  }

  private func close(_ connection: NWConnection) {
    connection.cancel()
    self.connections.removeValue(forKey: ObjectIdentifier(connection))
  }
}
