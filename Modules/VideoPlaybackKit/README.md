# VideoPlaybackKit

VideoPlaybackKit is a Swift package for presenting an AVKit video player from SwiftUI on iPhone, iPad, and Apple TV. It owns the playback session, including Picture in Picture, AirPlay routing, optional metadata and subtitles, and a temporary on-disk cache for compatible sources. The host app supplies media URLs and decides what to do with playback progress.

## Requirements

- Swift 6.4
- iOS 27.2, iPadOS 27.2, or tvOS 27.2
- Apple system frameworks. The package has no third-party dependencies.

## Installation

Add this directory as a local Swift package and link the `VideoPlaybackKit` product to your app target. In Xcode, select `Modules/VideoPlaybackKit` when adding the local package.

## Usage

Attach `.videoPlayback()` once at the SwiftUI window root. Descendant views can open a URL through `@Environment(\.openVideo)`.

```swift
import SwiftUI
import VideoPlaybackKit

@main
struct ExampleApp: App {
  var body: some Scene {
    WindowGroup {
      VideoButton(url: URL(string: "https://example.com/video.mp4")!)
        .videoPlayback()
    }
  }
}

struct VideoButton: View {
  @Environment(\.openVideo) private var openVideo

  let url: URL

  var body: some View {
    Button("Play") {
      self.openVideo(self.url)
    }
  }
}
```

`openVideo` also accepts optional metadata, a WebVTT URL with a language tag, and an asynchronous progress callback.

```swift
openVideo(
  videoURL,
  metadata: .init(title: "Field Notes", subtitle: "Chapter 1"),
  subtitlesVTTURL: subtitlesURL,
  subtitlesLanguage: "en",
  progressMilestone: .init(fraction: 0.8) {
    // Record progress in the host app.
  },
)
```

The progress callback fires once per playback session when the playback position reaches the specified fraction of the video duration. A seek can also reach the threshold.

Use the optional `completion` callback to clear a loading indicator when the player finishes opening. It receives `true` once the player is presented and `false` if it could not be presented.

Use `.videoPlayback(urlSession: session)` to share a `URLSession` across artwork, external WebVTT subtitles, and MP4 byte-range downloads for local HLS. AVKit manages requests for supplied HLS playlists and the local HLS endpoint.

## Playback behavior

- **Metadata.** Supply a title, subtitle, artwork URL, description, genre, content rating, or release year. AVKit and the AirPlay receiver determine which fields appear in their interfaces.
- **HLS.** The package accepts existing `.m3u8` playlists and repackages compatible local and remote MP4 files with H.264 video and optional AAC-LC audio into fragmented MP4 segments without transcoding. Remote MP4 sources must support HTTP byte-range requests. If the package cannot prepare an HLS stream, the opening completion reports failure.
- **WebVTT.** External WebVTT subtitles are published as a selectable rendition in the generated HLS stream. Supplied HLS playlists expose the tracks declared in the playlist.
- **Disk cache.** For remote MP4 sources served through local HLS, the package prefetches byte ranges to disk. The cache is limited to 8 GiB and keeps a 1 GiB free-space reserve. Cached ranges remain available during the session if the origin becomes unavailable. The cache is cleared when the player closes.
- **AirPlay.** On iPhone and iPad, the local HLS server opens a network endpoint for AirPlay. The sender and receiver need to be reachable on the same IPv4 Wi-Fi network. Playback returns to the loopback endpoint when AirPlay or Wi-Fi disconnects, using the same cache and restoring the playback position.

## Host app configuration

- Enable the **Audio, AirPlay, and Picture in Picture** background mode (`UIBackgroundModes` with `audio`) for Picture in Picture and background playback.
- Set `NSAppTransportSecurity.NSAllowsLocalNetworking` to `YES` in the app's Info.plist to allow local HTTP playback. AirPlay performs system route selection, and the HLS server accepts incoming TCP connections. If the host app makes its own outgoing connections to other devices on the local network, provide a user-facing `NSLocalNetworkUsageDescription` for those operations. [Apple's local network privacy guidance](https://developer.apple.com/documentation/technotes/tn3179-understanding-local-network-privacy)
