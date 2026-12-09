// swift-tools-version: 6.4
import PackageDescription

#if TUIST
  import struct ProjectDescription.PackageSettings
  import struct ProjectDescription.Settings

  // Match the app's iOS deployment target for modules that use Observation.
  let appModuleSettings = Settings.settings(base: ["IPHONEOS_DEPLOYMENT_TARGET[sdk=iphone*]": "27.2"])
  let packageSettings: PackageSettings = .init(targetSettings: [
    "IchimeAuthSession": appModuleSettings,
    "IchimeCore": appModuleSettings,
    "IchimeLibrary": appModuleSettings,
    "IchimeOngoings": appModuleSettings,
    "IchimeSettings": appModuleSettings,
    "IchimeShow": appModuleSettings,
  ])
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
    .package(path: "../Modules/IchimeUtils"),
    .package(url: "https://github.com/appmetrica/appmetrica-sdk-ios.git", from: "7.0.0"),
    .package(url: "https://github.com/apple/swift-collections.git", .upToNextMinor(from: "1.7.5")),
  ],
)
