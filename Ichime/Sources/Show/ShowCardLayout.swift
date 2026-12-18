import SwiftUI

struct ShowCardLayout: DynamicProperty {
  // MARK: SwiftUI Properties

  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
  #endif

  // MARK: Properties

  #if os(tvOS)
    let spacing: CGFloat = 64
  #else
    let spacing: CGFloat = 12
  #endif

  // MARK: Computed Properties

  var columnCount: Int {
    #if os(tvOS)
      return 5
    #else
      return switch (self.horizontalSizeClass, self.verticalSizeClass) {
      case (.regular, .regular): 7
      case (.compact, .regular): 3
      case (.regular, .compact), (.compact, .compact): 4
      default: 2
      }
    #endif
  }
}
