// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeSettings",
  products: [
    .library(name: "IchimeSettings", targets: ["IchimeSettings"])
  ],
  dependencies: [
    .package(url: "https://github.com/fatbobman/ObservableDefaults.git", .upToNextMinor(from: "1.8.10"))
  ],
  targets: [
    .target(
      name: "IchimeSettings",
      dependencies: [.product(name: "ObservableDefaults", package: "ObservableDefaults")],
    )
  ],
)
