// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "Anime365Kit",
  products: [
    .library(name: "Anime365Kit", targets: ["Anime365Kit"])
  ],
  dependencies: [
    .package(url: "https://github.com/apple/swift-http-types", .upToNextMinor(from: "1.7.0")),
    .package(url: "https://github.com/apple/swift-openapi-runtime", .upToNextMinor(from: "1.13.4")),
    .package(url: "https://github.com/apple/swift-openapi-generator", .upToNextMinor(from: "1.14.4")),
    .package(url: "https://github.com/apple/swift-openapi-urlsession", .upToNextMinor(from: "1.4.0")),
  ],
  targets: [
    .target(
      name: "Anime365Kit",
      dependencies: [
        .product(name: "HTTPTypes", package: "swift-http-types"),
        .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
        .product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession"),
      ],
    ),
    .testTarget(name: "Anime365KitTests", dependencies: ["Anime365Kit"]),
  ],
)
