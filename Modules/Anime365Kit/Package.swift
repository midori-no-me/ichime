// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "Anime365Kit",
  products: [
    .library(name: "Anime365Kit", targets: ["Anime365Kit"])
  ],
  dependencies: [
    .package(path: "../IchimeUtils"),
    .package(url: "https://github.com/apple/swift-http-types", exact: "1.9.0"),
    .package(url: "https://github.com/apple/swift-openapi-runtime", exact: "1.13.4"),
    .package(url: "https://github.com/apple/swift-openapi-generator", exact: "1.14.4"),
    .package(url: "https://github.com/apple/swift-openapi-urlsession", exact: "1.4.0"),
  ],
  targets: [
    .target(
      name: "Anime365Kit",
      dependencies: [
        "IchimeUtils",
        .product(name: "HTTPTypes", package: "swift-http-types"),
        .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
        .product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession"),
      ],
    ),
    .testTarget(name: "Anime365KitTests", dependencies: ["Anime365Kit"]),
  ],
)
