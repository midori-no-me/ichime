// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "SenPlayerKit",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "SenPlayerKit", targets: ["SenPlayerKit"])
  ],
  targets: [.target(name: "SenPlayerKit")],
)
