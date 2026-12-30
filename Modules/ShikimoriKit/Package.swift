// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "ShikimoriKit",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "ShikimoriKit", targets: ["ShikimoriKit"])
  ],
  dependencies: [
    .package(url: "https://github.com/apple/swift-http-types", exact: "1.9.0"),
    .package(url: "https://github.com/apple/swift-openapi-runtime", exact: "1.13.4"),
    .package(url: "https://github.com/apple/swift-openapi-urlsession", exact: "1.4.0"),
  ],
  targets: [
    .target(
      name: "ShikimoriKit",
      dependencies: [
        .product(name: "HTTPTypes", package: "swift-http-types"),
        .product(name: "OpenAPIRuntime", package: "swift-openapi-runtime"),
        .product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession"),
      ],
    )
  ],
)
