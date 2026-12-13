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
    .package(path: "../ShikimoriKit"),
  ],
  targets: [
    .target(name: "IchimeShow", dependencies: ["Anime365Kit", "IchimeSettings", "ShikimoriKit"])
  ],
)
