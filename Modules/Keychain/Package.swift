// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "Keychain",
  products: [
    .library(name: "Keychain", targets: ["Keychain"])
  ],
  targets: [
    .target(name: "Keychain")
  ],
)
