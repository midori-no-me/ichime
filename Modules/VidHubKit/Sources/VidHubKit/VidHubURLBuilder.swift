import Foundation

public enum VidHubURLBuilder {
  // MARK: Static Properties

  public static let appStoreURL = URL(string: "itms-apps://apps.apple.com/app/id1659622164")!

  private static let unreservedQueryCharacters = CharacterSet(
    charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
  )

  // MARK: Static Functions

  public static func playbackURL(videoURL: URL, subtitlesURL: URL? = nil, filename: String? = nil) -> URL? {
    var components = URLComponents()
    components.scheme = "open-vidhub"
    components.host = "x-callback-url"
    components.path = "/play"
    var items = [URLQueryItem(name: "url", value: videoURL.absoluteString)]
    if let subtitlesURL {
      items.append(URLQueryItem(name: "sub", value: subtitlesURL.absoluteString))
    }
    if let filename {
      items.append(URLQueryItem(name: "filename", value: filename))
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
