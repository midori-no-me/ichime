import SwiftUI

enum HorizontalSafeAreaPadding {
  static func effectiveLength(_ length: CGFloat?) -> CGFloat? {
    #if os(tvOS)
      // The system safe area already provides the horizontal inset on tvOS.
      0
    #else
      length
    #endif
  }
}

extension View {
  func horizontalSafeAreaPadding(_ length: CGFloat? = nil) -> some View {
    self.safeAreaPadding(.horizontal, HorizontalSafeAreaPadding.effectiveLength(length))
  }
}
