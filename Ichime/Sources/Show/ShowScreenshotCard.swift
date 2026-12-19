import SwiftUI

struct ShowScreenshotCard: View {
  // MARK: Properties

  let imageURL: URL

  #if os(tvOS)
    // Match the borderless button's image corner radius.
    private let cornerRadius: CGFloat = 24
  #else
    private let cornerRadius: CGFloat = 12
  #endif

  // MARK: Content Properties

  var body: some View {
    Color.black
      .aspectRatio(16 / 9, contentMode: .fit)
      .overlay {
        AsyncImage(url: self.imageURL, transaction: .init(animation: .default)) { phase in
          if let image = phase.image {
            image.resizable()
              .scaledToFit()
          }
          else if phase.error != nil {
            Image(systemName: "photo.trianglebadge.exclamationmark")
          }
          else if phase.image == nil {
            Image(systemName: "photo")
          }
          else {
            EmptyView()
          }
        }
        .colorScheme(.dark)
      }
      .hoverEffect(.highlight)
      .accessibilityElement(children: .ignore)
      #if !os(tvOS)
        .overlay {
          RoundedRectangle(cornerRadius: self.cornerRadius, style: .circular)
          .strokeBorder(.quinary, lineWidth: 1)
        }
        .clipShape(.rect(cornerRadius: self.cornerRadius, style: .circular))
      #endif
  }
}
