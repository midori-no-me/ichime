import Foundation

enum HLSPlaylist {
  // MARK: Nested Types

  struct SubtitleRendition {
    let groupID: String
    let name: String
    let language: String?
    let mediaPlaylistURI: String
  }

  struct MediaSegment {
    let duration: TimeInterval
    let uri: String
  }

  private struct Attribute {
    // MARK: Properties

    let name: String
    let value: String

    // MARK: Lifecycle

    init(_ name: String, _ value: String) {
      self.name = name
      self.value = value
    }

    // MARK: Static Functions

    static func quotedString(_ name: String, _ value: String) -> Self {
      Self(name, #""\#(value)""#)
    }
  }

  // MARK: Static Properties

  private static let playlistHeader = [
    Self.tag("EXTM3U"),
    Self.tag("EXT-X-VERSION", value: 7),
  ]
  private static let decimalLocale = Locale(identifier: "en_US_POSIX")

  // MARK: Static Functions

  static func multivariantPlaylist(
    bandwidth: Int,
    codecs: String,
    mediaPlaylistURI: String,
    subtitleRendition: SubtitleRendition?,
  ) -> Data {
    var lines = Self.playlistHeader
    lines.append(Self.tag("EXT-X-INDEPENDENT-SEGMENTS"))

    var variantStreamAttributes: [Attribute] = [
      Attribute("BANDWIDTH", String(bandwidth)),
      .quotedString("CODECS", codecs),
    ]
    if let subtitleRendition {
      lines.append(Self.subtitleRenditionTag(subtitleRendition))
      variantStreamAttributes.append(.quotedString("SUBTITLES", subtitleRendition.groupID))
    }
    lines.append(Self.tag("EXT-X-STREAM-INF", attributeList: variantStreamAttributes))
    lines.append(mediaPlaylistURI)
    return Self.encode(lines)
  }

  static func vodMediaPlaylist(
    segments: [MediaSegment],
    mediaInitializationSectionURI: String? = nil,
  ) -> Data {
    let targetDuration = Int(ceil(segments.map(\.duration).max() ?? 1))
    var lines = Self.playlistHeader
    lines.append(Self.tag("EXT-X-TARGETDURATION", value: targetDuration))
    lines.append(Self.tag("EXT-X-PLAYLIST-TYPE", value: "VOD"))
    lines.append(Self.tag("EXT-X-MEDIA-SEQUENCE", value: 0))
    if let mediaInitializationSectionURI {
      lines.append(Self.tag("EXT-X-MAP", attributeList: [.quotedString("URI", mediaInitializationSectionURI)]))
    }
    for segment in segments {
      lines.append(Self.extinfTag(duration: segment.duration))
      lines.append(segment.uri)
    }
    lines.append(Self.tag("EXT-X-ENDLIST"))
    return Self.encode(lines)
  }

  private static func subtitleRenditionTag(_ rendition: SubtitleRendition) -> String {
    var attributeList = [Attribute("TYPE", "SUBTITLES")]
    if let language = rendition.language {
      attributeList.append(.quotedString("LANGUAGE", language))
    }
    attributeList.append(contentsOf: [
      .quotedString("GROUP-ID", rendition.groupID),
      .quotedString("NAME", rendition.name),
      Attribute("DEFAULT", "YES"),
      Attribute("AUTOSELECT", "YES"),
      .quotedString("URI", rendition.mediaPlaylistURI),
    ])
    return Self.tag("EXT-X-MEDIA", attributeList: attributeList)
  }

  private static func extinfTag(duration: TimeInterval) -> String {
    let seconds = String(format: "%.6f", locale: Self.decimalLocale, duration)
    return Self.tag("EXTINF", value: "\(seconds),")
  }

  private static func tag(_ name: String, value: (any CustomStringConvertible)? = nil) -> String {
    guard let value else { return "#\(name)" }

    return "#\(name):\(value)"
  }

  private static func tag(_ name: String, attributeList: [Attribute]) -> String {
    let value = attributeList.map { "\($0.name)=\($0.value)" }.joined(separator: ",")
    return Self.tag(name, value: value)
  }

  private static func encode(_ lines: [String]) -> Data {
    Data((lines + [""]).joined(separator: "\n").utf8)
  }
}
