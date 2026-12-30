// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeShowEpisode",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeShowEpisode", targets: ["IchimeShowEpisode"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../IchimeAuthSession"),
    .package(path: "../IchimeSettings"),
    .package(path: "../IchimeShow"),
    .package(path: "../IchimeUtils"),
    .package(url: "https://github.com/apple/swift-collections.git", exact: "1.7.8"),
  ],
  targets: [
    .target(
      name: "IchimeShowEpisode",
      dependencies: [
        "Anime365Kit",
        "IchimeAuthSession",
        "IchimeSettings",
        "IchimeShow",
        "IchimeUtils",
        .product(name: "OrderedCollections", package: "swift-collections"),
      ],
    )
  ],
)
