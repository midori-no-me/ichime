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
    .package(path: "../IchimeUtils"),
    .package(path: "../Keychain"),
    .package(path: "../ShikimoriKit"),
    .package(url: "https://github.com/apple/swift-openapi-runtime", exact: "1.13.4"),
    .package(url: "https://github.com/fatbobman/ObservableDefaults.git", exact: "1.8.10"),
  ],
  targets: [
    .target(
      name: "IchimeAuthSession",
      dependencies: [
        "Anime365Kit",
        "IchimeUtils",
        "Keychain",
        "ShikimoriKit",
        .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
        .product(name: "ObservableDefaults", package: "ObservableDefaults"),
      ],
    )
  ],
)
