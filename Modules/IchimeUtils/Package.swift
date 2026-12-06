// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeUtils",
  products: [
    .library(name: "IchimeUtils", targets: ["IchimeUtils"])
  ],
  targets: [
    .target(name: "IchimeUtils"),
    .testTarget(name: "IchimeUtilsTests", dependencies: ["IchimeUtils"]),
  ],
)
