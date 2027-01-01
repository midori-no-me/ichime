import IchimeShow
import SwiftUI

struct ShowDescriptionView: View {
  // MARK: Nested Types

  struct Presentation: Identifiable {
    let id = UUID()
    let description: ShowDescription
  }

  // MARK: Properties

  let description: ShowDescription

  // MARK: Content Properties

  var body: some View {
    TextDetailsSheet(title: Text(verbatim: self.description.source)) {
      Text(verbatim: self.description.paragraphText)
    }
  }
}
