// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "VLCKit",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "VLCKit", targets: ["VLCKit"])
  ],
  targets: [.target(name: "VLCKit")],
)
