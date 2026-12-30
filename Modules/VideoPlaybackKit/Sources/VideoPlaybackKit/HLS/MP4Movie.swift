import Foundation

struct MP4Movie {
  // MARK: Nested Types

  struct Fragment {
    let header: Data
    let ranges: [Range<Int>]
    let size: Int
  }

  struct Segment {
    let start: TimeInterval
    let duration: TimeInterval

    fileprivate let video: Range<Int>
    fileprivate let audio: Range<Int>
    fileprivate let size: Int
  }

  // MARK: Properties

  let initialization: Data
  let segments: [Segment]
  let size: Int
  let mediaRanges: [Range<Int>]
  let codecs: String
  let peakBandwidth: Int

  private let video: MP4Track
  private let audio: MP4Track?

  // MARK: Lifecycle

  init(source: MP4RangeSource) async throws {
    var offset = 0
    var fileSize = 0
    var media: [Range<Int>] = []
    var movie: MP4Box?

    for _ in 0..<64 {
      let first = try await source.read(offset..<(offset + 8))
      fileSize = first.size
      var header = first.data
      if try header.mp4UInt32(0) == 1 {
        header.append(try await source.read((offset + 8)..<(offset + 16)).data)
      }
      let (type, length, headerSize) = try MP4Box.header(header, remaining: fileSize - offset)
      if type == "mdat" {
        media.append((offset + headerSize)..<(offset + length))
      }
      if type == "moov" {
        guard movie == nil, length <= 12 * 1_024 * 1_024 else { throw HLSStreamError.unsupportedMP4 }

        let data = try await source.read(offset..<(offset + length)).data
        movie = MP4Box(type: type, data: data, headerSize: headerSize)
      }
      offset += length
      if offset == fileSize { break }
    }

    guard offset == fileSize, let movie, !media.isEmpty else { throw HLSStreamError.unsupportedMP4 }

    let tracks = try MP4Box.children(in: movie.payload).filter { $0.type == "trak" }
      .map { try MP4Track($0, mediaRanges: media) }
    guard tracks.filter(\.isVideo).count == 1, tracks.count <= 2,
      let video = tracks.first(where: \.isVideo), video.samples[0].isSync
    else { throw HLSStreamError.unsupportedMP4 }

    let audio = tracks.first { !$0.isVideo }
    self.size = fileSize
    self.mediaRanges = media.filter { !$0.isEmpty }
    self.video = video
    self.audio = audio
    self.codecs = tracks.map(\.codec).joined(separator: ",")
    self.segments = try Self.makeSegments(video: video, audio: audio)
    self.peakBandwidth = self.segments.map { Int(ceil(Double($0.size * 8) / $0.duration)) }.max() ?? 1

    var trackDefaults = Data()
    for track in tracks {
      var defaults = Data()
      for value in [track.id, 1, 0, 0, 0] as [UInt32] { defaults.appendMP4(value) }
      trackDefaults.append(MP4Box.full("trex", defaults))
    }
    var fileType = Data("iso6".utf8)
    fileType.appendMP4(UInt32(0))
    fileType.append(contentsOf: "iso6mp41".utf8)
    let movieHeader = try MP4Track.zeroDuration(movie.child("mvhd"), version0Offset: 16, version1Offset: 24)
    self.initialization =
      MP4Box.make("ftyp", fileType)
      + MP4Box.make(
        "moov",
        movieHeader + tracks.reduce(into: Data()) { $0.append($1.initialization) }
          + MP4Box.make("mvex", trackDefaults),
      )
  }

  // MARK: Static Functions

  private static func makeSegments(video: MP4Track, audio: MP4Track?) throws -> [Segment] {
    var cuts = [0]
    var lastCut: UInt64 = 0
    let target = UInt64(video.timescale) * 6
    for (index, sample) in video.samples.enumerated() where sample.isSync && sample.decodeTime - lastCut >= target {
      cuts.append(index)
      lastCut = sample.decodeTime
    }
    cuts.append(video.samples.count)

    var result: [Segment] = []
    var firstAudio = 0
    for (first, end) in zip(cuts, cuts.dropFirst()) {
      let start = Double(video.samples[first].decodeTime) / Double(video.timescale)
      let boundary =
        end < video.samples.count
        ? Double(video.samples[end].decodeTime) / Double(video.timescale)
        : max(video.duration, audio?.duration ?? 0)
      var nextAudio = firstAudio
      if let audio {
        while nextAudio < audio.samples.count,
          Double(audio.samples[nextAudio].decodeTime) / Double(audio.timescale) < boundary
        {
          nextAudio += 1
        }
      }
      let audioSize = audio?.samples[firstAudio..<nextAudio].reduce(0) { $0 + Int($1.size) } ?? 0
      let size = video.samples[first..<end].reduce(audioSize) { $0 + Int($1.size) }
      guard boundary > start, boundary - start <= 60, size <= 128 * 1_024 * 1_024 else {
        throw HLSStreamError.unsupportedMP4
      }

      result.append(
        Segment(
          start: start,
          duration: boundary - start,
          video: first..<end,
          audio: firstAudio..<nextAudio,
          size: size,
        )
      )
      firstAudio = nextAudio
    }
    return result
  }

  private static func fragmentTrackSize(_ count: Int) -> Int {
    // traf header, tfhd, tfdt, and trun with four per-sample fields.
    8 + 16 + 20 + 20 + 16 * count
  }

  private static func fragmentTrack(_ track: MP4Track, samples: ArraySlice<MP4Track.Sample>, offset: Int) -> Data {
    var trackID = Data()
    trackID.appendMP4(track.id)
    var baseTime = Data()
    baseTime.appendMP4(samples.first?.decodeTime ?? 0)
    var run = Data()
    run.appendMP4(UInt32(samples.count))
    run.appendMP4(UInt32(offset))
    for sample in samples {
      run.appendMP4(sample.duration)
      run.appendMP4(sample.size)
      run.appendMP4(UInt32(sample.isSync ? 0x0200_0000 : 0x0101_0000))
      run.appendMP4(sample.compositionOffset)
    }
    return MP4Box.make(
      "traf",
      MP4Box.full("tfhd", flags: 0x0002_0000, trackID)
        + MP4Box.full("tfdt", flags: 0x0100_0000, baseTime)
        + MP4Box.full("trun", flags: 0x0100_0F01, run),
    )
  }

  // MARK: Functions

  func fragment(at index: Int) -> Fragment {
    let segment = self.segments[index]
    let videoSamples = self.video.samples[segment.video]
    let audioSamples = self.audio.map { $0.samples[segment.audio] }
    let videoSize = videoSamples.reduce(0) { $0 + Int($1.size) }

    var serial = Data()
    serial.appendMP4(UInt32(index + 1))
    let fragmentHeader = MP4Box.full("mfhd", serial)
    let trackSize =
      Self.fragmentTrackSize(videoSamples.count)
      + (audioSamples.map { $0.isEmpty ? 0 : Self.fragmentTrackSize($0.count) } ?? 0)
    let payloadStart = 8 + fragmentHeader.count + trackSize + 8
    var tracks = Self.fragmentTrack(self.video, samples: videoSamples, offset: payloadStart)
    if let audio, let audioSamples, !audioSamples.isEmpty {
      tracks.append(Self.fragmentTrack(audio, samples: audioSamples, offset: payloadStart + videoSize))
    }

    var header = MP4Box.make("moof", fragmentHeader + tracks)
    header.appendMP4(UInt32(segment.size + 8))
    header.append(contentsOf: "mdat".utf8)
    var ranges: [Range<Int>] = []
    for samples in [videoSamples, audioSamples].compactMap({ $0 }) {
      for sample in samples {
        let range = sample.offset..<(sample.offset + Int(sample.size))
        if let last = ranges.last, last.upperBound == range.lowerBound {
          ranges[ranges.count - 1] = last.lowerBound..<range.upperBound
        }
        else {
          ranges.append(range)
        }
      }
    }
    return Fragment(header: header, ranges: ranges, size: header.count + segment.size)
  }
}
