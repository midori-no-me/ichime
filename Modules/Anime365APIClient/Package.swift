// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "Anime365APIClient",
  products: [
    .library(name: "Anime365APIClient", targets: ["Anime365APIClient"])
  ],
  dependencies: [
    .package(url: "https://github.com/apple/swift-http-types", .upToNextMinor(from: "1.7.0")),
    .package(url: "https://github.com/apple/swift-openapi-runtime", .upToNextMinor(from: "1.13.4")),
    .package(url: "https://github.com/apple/swift-openapi-generator", .upToNextMinor(from: "1.14.4")),
  ],
  targets: [
    .target(
      name: "Anime365APIClient",
      dependencies: [
        .product(name: "HTTPTypes", package: "swift-http-types"),
        .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
      ],
      exclude: ["openapi.yaml", "openapi-generator-config.yaml"],
    )
  ],
)
