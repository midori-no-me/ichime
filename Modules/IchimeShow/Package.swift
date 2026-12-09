// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeShow",
  products: [
    .library(name: "IchimeShow", targets: ["IchimeShow"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../IchimeSettings"),
  ],
  targets: [
    .target(name: "IchimeShow", dependencies: ["Anime365Kit", "IchimeSettings"])
  ],
)
