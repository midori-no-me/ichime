// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeShow",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeShow", targets: ["IchimeShow"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../IchimeSettings"),
    .package(path: "../IchimeUtils"),
    .package(path: "../ShikimoriKit"),
    .package(url: "https://github.com/apple/swift-collections.git", exact: "1.7.8"),
  ],
  targets: [
    .target(
      name: "IchimeShow",
      dependencies: [
        "Anime365Kit",
        "IchimeSettings",
        "IchimeUtils",
        "ShikimoriKit",
        .product(name: "OrderedCollections", package: "swift-collections"),
      ],
    )
  ],
)
