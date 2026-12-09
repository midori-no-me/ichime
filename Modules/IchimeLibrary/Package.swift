// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeLibrary",
  products: [
    .library(name: "IchimeLibrary", targets: ["IchimeLibrary"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../IchimeAuthSession"),
    .package(path: "../IchimeSettings"),
    .package(path: "../IchimeShow"),
  ],
  targets: [
    .target(
      name: "IchimeLibrary",
      dependencies: ["Anime365Kit", "IchimeAuthSession", "IchimeSettings", "IchimeShow"],
    )
  ],
)
