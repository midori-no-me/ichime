// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeCore",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeCore", targets: ["IchimeCore"])
  ],
  targets: [
    .target(name: "IchimeCore")
  ],
)
