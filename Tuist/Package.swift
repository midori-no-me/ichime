// swift-tools-version: 6.4
import PackageDescription

#if TUIST
  import struct ProjectDescription.PackageSettings

  let packageSettings: PackageSettings = .init(productTypes: [:])
#endif

let package = Package(
  name: "Inazuma",
  dependencies: [
    .package(path: "../Modules/IchimeAuthSession"),
    .package(path: "../Modules/IchimeCore"),
    .package(path: "../Modules/IchimeLibrary"),
    .package(path: "../Modules/IchimeOngoings"),
    .package(path: "../Modules/IchimeSettings"),
    .package(path: "../Modules/IchimeShow"),
    .package(path: "../Modules/IchimeShowDetails"),
    .package(path: "../Modules/IchimeTopScored"),
    .package(path: "../Modules/IchimeUtils"),
    .package(url: "https://github.com/appmetrica/appmetrica-sdk-ios.git", from: "7.0.0"),
    .package(url: "https://github.com/apple/swift-collections.git", .upToNextMinor(from: "1.7.5")),
  ],
)
