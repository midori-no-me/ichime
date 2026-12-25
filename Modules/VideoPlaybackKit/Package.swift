// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "VideoPlaybackKit",
  defaultLocalization: "en",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "VideoPlaybackKit", targets: ["VideoPlaybackKit"])
  ],
  targets: [
    .target(name: "VideoPlaybackKit", resources: [.process("Resources")])
  ],
)
