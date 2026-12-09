// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeOngoings",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeOngoings", targets: ["IchimeOngoings"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../IchimeSettings"),
    .package(path: "../IchimeShow"),
  ],
  targets: [
    .target(
      name: "IchimeOngoings",
      dependencies: ["Anime365Kit", "IchimeSettings", "IchimeShow"],
    )
  ],
)
