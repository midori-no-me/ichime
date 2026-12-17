import SwiftUI

extension View {
  func horizontalSafeAreaPadding(_ length: CGFloat? = nil) -> some View {
    #if os(tvOS)
      // The system safe area already provides the horizontal inset on tvOS.
      self
    #else
      self.safeAreaPadding(.horizontal, length)
    #endif
  }
}
