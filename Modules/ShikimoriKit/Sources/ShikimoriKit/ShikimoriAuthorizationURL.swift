import Foundation

public enum ShikimoriAuthorizationURL {
  public static func make(baseURL: URL, clientID: String, redirectURI: URL, state: String, challenge: String) -> URL {
    baseURL.appendingPathComponent("oauth/authorize").appending(queryItems: [
      .init(name: "response_type", value: "code"),
      .init(name: "client_id", value: clientID),
      .init(name: "redirect_uri", value: redirectURI.absoluteString),
      .init(name: "state", value: state),
      .init(name: "code_challenge", value: challenge),
      .init(name: "code_challenge_method", value: "S256"),
    ])
  }
}
