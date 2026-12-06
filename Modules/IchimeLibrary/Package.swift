// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeLibrary",
  platforms: [.iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "IchimeLibrary", targets: ["IchimeLibrary"])
  ],
  dependencies: [
    .package(path: "../IchimeAuthSession"),
    .package(path: "../IchimeSettings"),
  ],
  targets: [
    .target(
      name: "IchimeLibrary",
      dependencies: ["IchimeAuthSession", "IchimeSettings"],
    )
  ],
)
