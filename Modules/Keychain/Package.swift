// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "Keychain",
  platforms: [.iOS(.v15), .macOS(.v12)],
  products: [
    .library(name: "Keychain", targets: ["Keychain"])
  ],
  targets: [
    .target(name: "Keychain")
  ],
)
