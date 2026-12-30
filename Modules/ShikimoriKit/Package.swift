// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "ShikimoriKit",
  platforms: [.iOS("27.2"), .tvOS("27.2")],
  products: [
    .library(name: "ShikimoriKit", targets: ["ShikimoriKit"])
  ],
  targets: [
    .target(name: "ShikimoriKit")
  ],
)
