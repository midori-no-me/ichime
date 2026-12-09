// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeCore",
  products: [
    .library(name: "IchimeCore", targets: ["IchimeCore"])
  ],
  dependencies: [
    .package(path: "../IchimeSettings"),
  ],
  targets: [
    .target(
      name: "IchimeCore",
      dependencies: ["IchimeSettings"],
    )
  ],
)
