// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeShowCatalog",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeShowCatalog", targets: ["IchimeShowCatalog"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../IchimeAuthSession"),
    .package(path: "../IchimeCore"),
    .package(path: "../IchimeSettings"),
    .package(path: "../IchimeShow"),
    .package(path: "../IchimeUtils"),
    .package(path: "../ShikimoriKit"),
  ],
  targets: [
    .target(
      name: "IchimeShowCatalog",
      dependencies: [
        "Anime365Kit", "IchimeAuthSession", "IchimeCore", "IchimeSettings", "IchimeShow", "IchimeUtils", "ShikimoriKit",
      ],
    )
  ],
)
