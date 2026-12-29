import SwiftUI

struct ShowCardGrid<Content: View>: View {
  // MARK: Properties

  @ViewBuilder let content: () -> Content

  private var layout = ShowCardLayout()

  // MARK: Content Properties

  var body: some View {
    let column = GridItem(.flexible(minimum: 0), spacing: self.layout.spacing, alignment: .top)
    let columns = Array(repeating: column, count: self.layout.columnCount)

    LazyVGrid(columns: columns, spacing: self.layout.spacing, content: self.content)
  }
}
