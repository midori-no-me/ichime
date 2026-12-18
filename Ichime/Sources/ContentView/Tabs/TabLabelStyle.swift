import SwiftUI

extension Label {
  func tabLabelStyle(tvOS style: some LabelStyle = .titleOnly) -> some View {
    #if os(tvOS)
      self.labelStyle(style)
    #else
      self
    #endif
  }
}
