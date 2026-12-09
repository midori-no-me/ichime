// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeAuthSession",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeAuthSession", targets: ["IchimeAuthSession"])
  ],
  dependencies: [
    .package(path: "../Anime365Kit"),
    .package(path: "../Keychain"),
    .package(url: "https://github.com/apple/swift-openapi-runtime", .upToNextMinor(from: "1.13.4")),
    .package(url: "https://github.com/fatbobman/ObservableDefaults.git", .upToNextMinor(from: "1.8.10")),
  ],
  targets: [
    .target(
      name: "IchimeAuthSession",
      dependencies: [
        "Anime365Kit",
        "Keychain",
        .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
        .product(name: "ObservableDefaults", package: "ObservableDefaults"),
      ],
    )
  ],
)
