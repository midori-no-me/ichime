// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeSettings",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeSettings", targets: ["IchimeSettings"])
  ],
  dependencies: [
    .package(url: "https://github.com/fatbobman/ObservableDefaults.git", exact: "1.8.10"),
    .package(url: "https://github.com/apple/swift-collections.git", exact: "1.7.8"),
  ],
  targets: [
    .target(
      name: "IchimeSettings",
      dependencies: [
        .product(name: "ObservableDefaults", package: "ObservableDefaults"),
        .product(name: "OrderedCollections", package: "swift-collections"),
      ],
    )
  ],
)
