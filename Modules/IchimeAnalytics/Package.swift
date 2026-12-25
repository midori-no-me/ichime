// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "IchimeAnalytics",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "IchimeAnalytics", targets: ["IchimeAnalytics"])
  ],
  dependencies: [
    .package(path: "../IchimeCore"),
    .package(path: "../IchimeSettings"),
    .package(url: "https://github.com/appmetrica/appmetrica-sdk-ios.git", exact: "7.1.0"),
  ],
  targets: [
    .target(
      name: "IchimeAnalytics",
      dependencies: [
        "IchimeCore",
        "IchimeSettings",
        .product(name: "AppMetricaCore", package: "appmetrica-sdk-ios"),
        .product(name: "AppMetricaCrashes", package: "appmetrica-sdk-ios"),
      ],
    )
  ],
)
