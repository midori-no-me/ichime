// swift-tools-version: 6.4
import PackageDescription

#if TUIST
  import struct ProjectDescription.PackageSettings

  let packageSettings: PackageSettings = .init(productTypes: [:])
#endif

let package = Package(
  name: "Inazuma",
  dependencies: [
    .package(path: "../Modules/InfuseKit"),
    .package(path: "../Modules/IchimeAuthSession"),
    .package(path: "../Modules/IchimeCore"),
    .package(path: "../Modules/IchimeLibrary"),
    .package(path: "../Modules/IchimeSettings"),
    .package(path: "../Modules/IchimeShow"),
    .package(path: "../Modules/IchimeShowCatalog"),
    .package(path: "../Modules/IchimeShowDetails"),
    .package(path: "../Modules/IchimeShowEpisode"),
    .package(path: "../Modules/IchimeUtils"),
    .package(path: "../Modules/SenPlayerKit"),
    .package(path: "../Modules/VidHubKit"),
    .package(path: "../Modules/VideoPlaybackKit"),
    .package(path: "../Modules/VLCKit"),
    .package(url: "https://github.com/appmetrica/appmetrica-sdk-ios.git", exact: "7.1.0"),
    .package(url: "https://github.com/apple/swift-collections.git", exact: "1.7.8"),
  ],
)
