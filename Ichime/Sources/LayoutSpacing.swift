import CoreGraphics

enum LayoutSpacing {
  #if os(tvOS)
    static let section: CGFloat = 32
    static let metadataIcon: CGFloat = 8
  #else
    static let section: CGFloat = 24
    static let metadataIcon: CGFloat = 4
  #endif
}
