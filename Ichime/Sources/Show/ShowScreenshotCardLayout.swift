import SwiftUI

struct ShowScreenshotCardLayout: DynamicProperty {
  // MARK: SwiftUI Properties

  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  #endif

  // MARK: Computed Properties

  @MainActor var spacing: CGFloat {
    #if os(tvOS)
      48
    #else
      guard UIDevice.current.userInterfaceIdiom == .phone || self.horizontalSizeClass == .compact else {
        return 18
      }

      return 12
    #endif
  }

  var columnCount: Int {
    #if os(tvOS)
      4
    #else
      self.horizontalSizeClass == .regular ? 4 : 2
    #endif
  }
}
