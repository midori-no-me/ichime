import SwiftUI

struct PortraitPosterHeader<Content: View>: View {
  let posterURL: URL?
  @ViewBuilder let content: Content

  var body: some View {
    self.content
  }
}
