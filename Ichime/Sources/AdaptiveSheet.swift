import SwiftUI

extension View {
  func adaptiveSheet<Item: Identifiable, SheetContent: View>(
    item: Binding<Item?>,
    @ViewBuilder content: @escaping (Item) -> SheetContent,
  ) -> some View {
    #if os(tvOS)
      self.fullScreenCover(item: item) { item in
        content(item)
          .presentationBackground(.ultraThickMaterial)
      }
    #else
      self.sheet(item: item, content: content)
    #endif
  }
}
