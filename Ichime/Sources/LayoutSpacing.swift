import CoreGraphics

enum LayoutSpacing {
  #if os(tvOS)
    static let section: CGFloat = 32
  #else
    static let section: CGFloat = 24
  #endif
}
