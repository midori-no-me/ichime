import Foundation

struct MP4Track {
  // MARK: Nested Types

  struct Sample {
    let offset: Int
    let decodeTime: UInt64
    let duration: UInt32
    let size: UInt32
    let compositionOffset: Int32
    let isSync: Bool
  }

  private struct ChunkLayout {
    let firstChunk: Int
    let sampleCount: Int
  }

  // MARK: Properties

  let id: UInt32
  let timescale: UInt32
  let isVideo: Bool
  let codec: String
  let samples: [Sample]
  let initialization: Data

  // MARK: Computed Properties

  var duration: TimeInterval {
    guard let last = self.samples.last else { return 0 }

    return Double(last.decodeTime + UInt64(last.duration)) / Double(self.timescale)
  }

  // MARK: Lifecycle

  init(_ track: MP4Box, mediaRanges: [Range<Int>]) throws {
    let header = try track.child("tkhd")
    let media = try track.child("mdia")
    let mediaHeader = try media.child("mdhd")
    let handler = try media.child("hdlr")
    let kind = try handler.payload.mp4UInt32(8)
    self.isVideo = kind == 0x7669_6465
    guard self.isVideo || kind == 0x736F_756E else { throw HLSStreamError.unsupportedMP4 }

    self.id = try header.payload.mp4UInt32(header.payload.first == 1 ? 20 : 12)
    self.timescale = try mediaHeader.payload.mp4UInt32(mediaHeader.payload.first == 1 ? 20 : 12)
    guard self.id > 0, self.timescale > 0 else { throw HLSStreamError.unsupportedMP4 }

    let info = try media.child("minf")
    let table = try info.child("stbl")
    let entries = try table.child("stsd")
    let descriptions = try MP4Box.children(in: entries.payload.dropFirst(8))
    guard descriptions.count == 1, let description = descriptions.first else {
      throw HLSStreamError.unsupportedMP4
    }

    self.codec = try Self.codec(description, isVideo: self.isVideo)
    self.samples = try Self.readSamples(table, mediaRanges: mediaRanges)

    let emptyTable =
      entries.data
      + MP4Box.full("stts", Data(repeating: 0, count: 4))
      + MP4Box.full("stsc", Data(repeating: 0, count: 4))
      + MP4Box.full("stsz", Data(repeating: 0, count: 8))
      + MP4Box.full("stco", Data(repeating: 0, count: 4))
    let infoBoxes = try MP4Box.children(in: info.payload).filter { $0.type != "stbl" }
    let newInfo = MP4Box.make(
      "minf",
      infoBoxes.reduce(into: Data()) { $0.append($1.data) }
        + MP4Box.make("stbl", emptyTable),
    )
    let mediaBoxes = try MP4Box.children(in: media.payload).filter { $0.type != "minf" && $0.type != "mdhd" }
    let newMedia = MP4Box.make(
      "mdia",
      try Self.zeroDuration(mediaHeader, version0Offset: 16, version1Offset: 24)
        + mediaBoxes.reduce(into: Data()) { $0.append($1.data) } + newInfo,
    )
    let edits = try MP4Box.children(in: track.payload).filter { $0.type == "edts" }
    self.initialization = MP4Box.make(
      "trak",
      try Self.zeroDuration(header, version0Offset: 20, version1Offset: 28)
        + edits.reduce(into: Data()) { $0.append($1.data) } + newMedia,
    )
  }

  // MARK: Static Functions

  static func zeroDuration(_ box: MP4Box, version0Offset: Int, version1Offset: Int) throws -> Data {
    var payload = Data(box.payload)
    let offset = payload.first == 1 ? version1Offset : version0Offset
    let length = payload.first == 1 ? 8 : 4
    guard offset + length <= payload.count else { throw HLSStreamError.unsupportedMP4 }

    payload.replaceSubrange(offset..<(offset + length), with: repeatElement(UInt8(0), count: length))
    return MP4Box.make(box.type, payload)
  }

  private static func codec(_ description: MP4Box, isVideo: Bool) throws -> String {
    if isVideo, description.type == "avc1",
      let config = try MP4Box.children(in: description.payload.dropFirst(78)).first(where: { $0.type == "avcC" }),
      config.payload.count >= 4
    {
      return "avc1." + config.payload.dropFirst().prefix(3).map { String(format: "%02x", $0) }.joined()
    }
    if !isVideo, description.type == "mp4a",
      let config = try MP4Box.children(in: description.payload.dropFirst(28)).first(where: { $0.type == "esds" })
    {
      let stream = try Self.descriptor(in: config.payload.dropFirst(4), tag: 3)
      guard stream.count >= 3, stream[stream.startIndex + 2] & 0xE0 == 0 else {
        throw HLSStreamError.unsupportedMP4
      }

      let decoder = try Self.descriptor(in: stream.dropFirst(3), tag: 4)
      guard decoder.first == 0x40 else { throw HLSStreamError.unsupportedMP4 }

      let audio = try Self.descriptor(in: decoder.dropFirst(13), tag: 5)
      guard audio.first.map({ $0 >> 3 }) == 2 else { throw HLSStreamError.unsupportedMP4 }

      return "mp4a.40.2"
    }
    throw HLSStreamError.unsupportedMP4
  }

  private static func descriptor(in data: Data, tag: UInt8) throws -> Data {
    guard data.first == tag else { throw HLSStreamError.unsupportedMP4 }

    var length = 0
    for (index, byte) in data.dropFirst().prefix(4).enumerated() {
      length = (length << 7) | Int(byte & 127)
      if byte & 128 == 0, length <= data.count - index - 2 {
        return data.dropFirst(index + 2).prefix(length)
      }
    }
    throw HLSStreamError.unsupportedMP4
  }

  private static func readSamples(_ table: MP4Box, mediaRanges: [Range<Int>]) throws -> [Sample] {
    let children = try MP4Box.children(in: table.payload)
    let sizes = try table.child("stsz").payload
    let fixedSize = try sizes.mp4UInt32(4)
    let count = Int(try sizes.mp4UInt32(8))
    guard count > 0, count <= 800_000 else { throw HLSStreamError.unsupportedMP4 }

    let timestamps = try Self.expandRuns(try table.child("stts").payload, count: count)
    let composition = try children.first(where: { $0.type == "ctts" })
      .map { try Self.expandRuns($0.payload, count: count) }
    let sync = try children.first(where: { $0.type == "stss" }).map { box in
      let count = Int(try box.payload.mp4UInt32(4))
      guard count <= (box.payload.count - 8) / 4 else { throw HLSStreamError.unsupportedMP4 }

      return try Set((0..<count).map { Int(try box.payload.mp4UInt32(8 + 4 * $0)) - 1 })
    }

    guard let offsets = children.first(where: { $0.type == "co64" || $0.type == "stco" }) else {
      throw HLSStreamError.unsupportedMP4
    }

    let offsetWidth = offsets.type == "co64" ? 8 : 4
    let chunkCount = Int(try offsets.payload.mp4UInt32(4))
    guard chunkCount <= count, chunkCount <= (offsets.payload.count - 8) / offsetWidth else {
      throw HLSStreamError.unsupportedMP4
    }

    let map = try table.child("stsc").payload
    let mapCount = Int(try map.mp4UInt32(4))
    guard mapCount > 0, mapCount <= chunkCount, mapCount <= (map.count - 8) / 12 else {
      throw HLSStreamError.unsupportedMP4
    }

    let layouts = try (0..<mapCount).map { index in
      let offset = 8 + index * 12
      let first = Int(try map.mp4UInt32(offset))
      let sampleCount = Int(try map.mp4UInt32(offset + 4))
      guard first > 0, sampleCount > 0, try map.mp4UInt32(offset + 8) == 1 else {
        throw HLSStreamError.unsupportedMP4
      }

      return ChunkLayout(firstChunk: first, sampleCount: sampleCount)
    }
    guard layouts[0].firstChunk == 1,
      zip(layouts, layouts.dropFirst()).allSatisfy({ $0.firstChunk < $1.firstChunk })
    else { throw HLSStreamError.unsupportedMP4 }

    var samples: [Sample] = []
    samples.reserveCapacity(count)
    var layoutIndex = 0
    var decodeTime: UInt64 = 0
    for chunk in 0..<chunkCount {
      if layoutIndex + 1 < layouts.count, layouts[layoutIndex + 1].firstChunk == chunk + 1 { layoutIndex += 1 }
      let offset = 8 + offsetWidth * chunk
      var position =
        offsetWidth == 8
        ? Int(clamping: try offsets.payload.mp4UInt64(offset))
        : Int(try offsets.payload.mp4UInt32(offset))
      guard let media = mediaRanges.first(where: { $0.contains(position) }),
        layouts[layoutIndex].sampleCount <= count - samples.count
      else { throw HLSStreamError.unsupportedMP4 }

      for _ in 0..<layouts[layoutIndex].sampleCount {
        let index = samples.count
        let size = fixedSize == 0 ? try sizes.mp4UInt32(12 + index * 4) : fixedSize
        let duration = timestamps[index]
        guard size > 0, Int(size) <= media.upperBound - position, duration > 0 else {
          throw HLSStreamError.unsupportedMP4
        }

        samples.append(
          Sample(
            offset: position,
            decodeTime: decodeTime,
            duration: duration,
            size: size,
            compositionOffset: Int32(bitPattern: composition?[index] ?? 0),
            isSync: sync?.contains(index) ?? true,
          )
        )
        position += Int(size)
        decodeTime += UInt64(duration)
      }
    }
    guard samples.count == count else { throw HLSStreamError.unsupportedMP4 }

    return samples
  }

  private static func expandRuns(_ data: Data, count: Int) throws -> [UInt32] {
    let runCount = Int(try data.mp4UInt32(4))
    guard runCount <= count, runCount <= (data.count - 8) / 8 else { throw HLSStreamError.unsupportedMP4 }

    var output: [UInt32] = []
    output.reserveCapacity(count)
    for index in 0..<runCount {
      let length = Int(try data.mp4UInt32(8 + index * 8))
      guard length <= count - output.count else { throw HLSStreamError.unsupportedMP4 }

      output.append(contentsOf: repeatElement(try data.mp4UInt32(12 + index * 8), count: length))
    }
    guard output.count == count else { throw HLSStreamError.unsupportedMP4 }

    return output
  }
}
