import Foundation

public enum VLCURLBuilder {
  // MARK: Static Properties

  public static let appStoreURL = URL(string: "itms-apps://apps.apple.com/app/id650377962")!

  private static let unreservedQueryCharacters = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
  )

  // MARK: Static Functions

  /// VLC decodes fully escaped nested URLs once before passing them to its player.
  public static func playbackURL(videoURL: URL, subtitlesURL: URL? = nil) -> URL? {
    var components = URLComponents()
    components.scheme = "vlc-x-callback"
    components.host = "x-callback-url"
    components.path = "/stream"
    var items = [URLQueryItem(name: "url", value: videoURL.absoluteString)]
    if let subtitlesURL {
      items.append(URLQueryItem(name: "sub", value: subtitlesURL.absoluteString))
    }
    components.percentEncodedQueryItems = items.map { item in
      URLQueryItem(
        name: item.name,
        value: item.value?.addingPercentEncoding(withAllowedCharacters: self.unreservedQueryCharacters),
      )
    }
    return components.url
  }
}
