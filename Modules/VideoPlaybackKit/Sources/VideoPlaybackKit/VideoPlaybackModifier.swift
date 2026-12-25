import SwiftUI

extension View {
  /// Installs a video player and exposes its open action to the view hierarchy.
  @MainActor
  public func videoPlayback(urlSession: URLSession = .shared) -> some View {
    self.modifier(VideoPlaybackModifier(urlSession: urlSession))
  }
}

private struct VideoPlaybackModifier: ViewModifier {
  // MARK: SwiftUI Properties

  @StateObject private var player: NativeVideoPlayer

  // MARK: Lifecycle

  init(urlSession: URLSession) {
    self._player = StateObject(wrappedValue: NativeVideoPlayer(urlSession: urlSession))
  }

  // MARK: Content Methods

  func body(content: Content) -> some View {
    content
      .background {
        VideoPresentationAnchor(player: self.player)
      }
      .environment(\.openVideo, OpenVideoAction(open: self.player.open))
  }
}
