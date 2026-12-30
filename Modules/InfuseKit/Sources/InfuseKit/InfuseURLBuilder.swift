import Foundation

public enum InfuseURLBuilder {
  // MARK: Static Properties

  public static let appStoreURL = URL(string: "itms-apps://apps.apple.com/app/id1136220934")!

  private static let unreservedQueryCharacters = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
  )

  // MARK: Static Functions

  /// Builds a URL that opens the video in Infuse.
  /// - Parameter subtitlesURL: An optional subtitle URL whose path ends in a file extension such as `.ass`.
  ///   The server must serve the subtitle file without gzip compression.
  public static func playbackURL(videoURL: URL, subtitlesURL: URL? = nil, filename: String? = nil) -> URL? {
    var components = URLComponents()
    components.scheme = "infuse"
    components.host = "x-callback-url"
    components.path = "/play"
    var items = [URLQueryItem(name: "url", value: videoURL.absoluteString)]
    if let subtitlesURL {
      items.append(URLQueryItem(name: "sub", value: subtitlesURL.absoluteString))
    }
    if let filename {
      items.append(URLQueryItem(name: "filename", value: filename))
    }

    // Encode nested URLs in full, including any existing percent escapes and query delimiters.
    components.percentEncodedQueryItems = items.map { item in
      URLQueryItem(
        name: item.name,
        value: item.value?.addingPercentEncoding(withAllowedCharacters: self.unreservedQueryCharacters),
      )
    }
    return components.url
  }
}
