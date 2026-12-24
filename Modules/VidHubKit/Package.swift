// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "VidHubKit",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "VidHubKit", targets: ["VidHubKit"])
  ],
  targets: [.target(name: "VidHubKit")],
)
