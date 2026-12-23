// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "InfuseKit",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "InfuseKit", targets: ["InfuseKit"])
  ],
  targets: [.target(name: "InfuseKit")],
)
