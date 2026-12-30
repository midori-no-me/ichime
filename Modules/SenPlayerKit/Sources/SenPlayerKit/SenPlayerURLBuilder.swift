import Foundation

public enum SenPlayerURLBuilder {
  // MARK: Static Properties

  public static let appStoreURL = URL(string: "itms-apps://apps.apple.com/app/id6443975850")!

  private static let unreservedQueryCharacters = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
  )

  // MARK: Static Functions

  public static func playbackURL(videoURL: URL, subtitlesURL: URL? = nil, name: String? = nil) -> URL? {
    var components = URLComponents()
    components.scheme = "senplayer"
    components.host = "x-callback-url"
    components.path = "/play"
    var items = [URLQueryItem(name: "url", value: videoURL.absoluteString)]
    if let subtitlesURL {
      items.append(URLQueryItem(name: "sub", value: subtitlesURL.absoluteString))
    }
    if let name {
      items.append(URLQueryItem(name: "name", value: name))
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
