import Foundation

struct HLSWebVTT {
  // MARK: Nested Types

  private struct Cue {
    let start: TimeInterval
    let end: TimeInterval
    let text: String
  }

  // MARK: Properties

  private let header: String
  private let cues: [Cue]

  // MARK: Lifecycle

  init?(_ data: Data) {
    var text = String(decoding: data, as: UTF8.self)
    if text.hasPrefix("\u{FEFF}") { text.removeFirst() }
    let lines = text.replacingOccurrences(of: "\r\n", with: "\n")
      .replacingOccurrences(of: "\r", with: "\n")
      .components(separatedBy: "\n")
    let blocks = lines.split { $0.trimmingCharacters(in: .whitespaces).isEmpty }
    guard let signature = blocks.first?.first,
      signature == "WEBVTT" || signature.hasPrefix("WEBVTT ") || signature.hasPrefix("WEBVTT\t")
    else { return nil }

    var header = [signature, "X-TIMESTAMP-MAP=LOCAL:00:00:00.000,MPEGTS:0"]
    var cues: [Cue] = []
    for block in blocks.dropFirst() {
      if block.first == "STYLE" || block.first == "REGION" {
        header.append("\n" + block.joined(separator: "\n"))
      }
      else if let cue = Self.cue(block) {
        cues.append(cue)
      }
    }
    guard !cues.isEmpty else { return nil }

    self.header = header.joined(separator: "\n")
    self.cues = cues
  }

  // MARK: Static Functions

  private static func cue(_ block: ArraySlice<String>) -> Cue? {
    guard let first = block.first, first != "NOTE", !first.hasPrefix("NOTE "), !first.hasPrefix("NOTE\t") else {
      return nil
    }

    let timingLine = first.contains("-->") ? block.startIndex : block.index(after: block.startIndex)
    guard timingLine < block.endIndex else { return nil }

    let timing = block[timingLine].components(separatedBy: "-->")
    guard timing.count == 2,
      let start = Self.seconds(timing[0].trimmingCharacters(in: .whitespaces)),
      let stop = timing[1].split(whereSeparator: \.isWhitespace).first,
      let end = Self.seconds(String(stop)), end > start
    else { return nil }

    return Cue(start: start, end: end, text: block.joined(separator: "\n"))
  }

  private static func seconds(_ timestamp: String) -> TimeInterval? {
    let fields = timestamp.split(separator: ":", omittingEmptySubsequences: false)
    guard fields.count == 2 || fields.count == 3, let minutes = Int(fields[fields.count - 2]),
      let seconds = Double(fields[fields.count - 1]), (0..<60).contains(minutes), (0..<60).contains(seconds)
    else { return nil }

    let hours = fields.count == 3 ? Int(fields[0]) : 0
    guard let hours, hours >= 0 else { return nil }

    return Double(hours) * 3_600 + Double(minutes) * 60 + seconds
  }

  // MARK: Functions

  func segment(start: TimeInterval, duration: TimeInterval) -> Data {
    let end = start + duration
    let cues = self.cues.lazy.filter { $0.start < end && $0.end > start }.map(\.text)
    return Data(([self.header] + cues).joined(separator: "\n\n").appending("\n\n").utf8)
  }
}
