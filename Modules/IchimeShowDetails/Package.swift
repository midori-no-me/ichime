// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeShowDetails",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeShowDetails", targets: ["IchimeShowDetails"])
  ],
  dependencies: [
    .package(path: "../IchimeAuthSession"),
    .package(path: "../IchimeSettings"),
    .package(path: "../IchimeShow"),
    .package(path: "../IchimeUtils"),
    .package(path: "../ShikimoriKit"),
  ],
  targets: [
    .target(
      name: "IchimeShowDetails",
      dependencies: ["IchimeAuthSession", "IchimeSettings", "IchimeShow", "IchimeUtils", "ShikimoriKit"],
    )
  ],
)
