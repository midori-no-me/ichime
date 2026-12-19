import SwiftUI

struct ShowScreenshotCardLayout: DynamicProperty {
  // MARK: SwiftUI Properties

  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
  #endif

  // MARK: Computed Properties

  @MainActor var spacing: CGFloat {
    #if os(tvOS)
      48
    #else
      if UIDevice.current.userInterfaceIdiom == .phone || self.horizontalSizeClass == .compact {
        return 12
      }
      else {
        return 18
      }
    #endif
  }

  var columnCount: Int {
    #if os(tvOS)
      5
    #else
      self.horizontalSizeClass == .regular ? 4 : 2
    #endif
  }
}
