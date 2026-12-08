// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeOngoings",
  platforms: [.iOS(.v17), .macOS(.v14)],
  products: [
    .library(name: "IchimeOngoings", targets: ["IchimeOngoings"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../IchimeLibrary"),
    .package(path: "../IchimeSettings"),
    .package(path: "../IchimeShow"),
  ],
  targets: [
    .target(
      name: "IchimeOngoings",
      dependencies: ["Anime365Kit", "IchimeLibrary", "IchimeSettings", "IchimeShow"],
    )
  ],
)
