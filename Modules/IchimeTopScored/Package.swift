// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeTopScored",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeTopScored", targets: ["IchimeTopScored"])
  ],
  dependencies: [
    .package(path: "../IchimeShow")
  ],
  targets: [
    .target(name: "IchimeTopScored", dependencies: ["IchimeShow"])
  ],
)
