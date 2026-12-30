import SwiftUI

struct EpisodeCardLayout: DynamicProperty {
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
      guard UIDevice.current.userInterfaceIdiom == .phone || self.horizontalSizeClass == .compact else {
        return 18
      }

      return 12
    #endif
  }

  var columnCount: Int {
    #if os(tvOS)
      return 7
    #else
      return switch (self.horizontalSizeClass, self.verticalSizeClass) {
      case (.regular, .regular): 7
      default: 3
      }
    #endif
  }
}
