// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeCore",
  platforms: [.iOS(.v17), .macOS(.v14)],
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
