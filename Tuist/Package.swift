// swift-tools-version: 6.4
import PackageDescription

#if TUIST
  import struct ProjectDescription.PackageSettings

  let packageSettings: PackageSettings = .init(productTypes: [:])
#endif

let package = Package(
  name: "Inazuma",
  dependencies: [
    .package(path: "../Modules/Anime365APIClient"),
    .package(path: "../Modules/Keychain"),
    .package(url: "https://github.com/apple/swift-openapi-urlsession", .upToNextMinor(from: "1.4.0")),
    .package(url: "https://github.com/fatbobman/ObservableDefaults.git", .upToNextMinor(from: "1.8.10")),
    .package(url: "https://github.com/apple/swift-collections.git", .upToNextMinor(from: "1.7.5")),
  ],
)
