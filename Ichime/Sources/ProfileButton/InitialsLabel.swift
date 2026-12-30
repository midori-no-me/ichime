import IchimeUtils
import SwiftUI
import UIKit

struct InitialsLabel: View {
  // MARK: SwiftUI Properties

  @Environment(\.displayScale) private var displayScale
  @Environment(\.dynamicTypeSize) private var dynamicTypeSize

  // MARK: Properties

  let name: String

  // MARK: Computed Properties

  var body: Label<Text, Image> {
    Label {
      Text(verbatim: self.name)
    } icon: {
      self.icon
    }
  }

  private var iconSide: CGFloat {
    let traits = UITraitCollection(
      preferredContentSizeCategory: UIContentSizeCategory(self.dynamicTypeSize)
    )
    let lineHeight = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits).lineHeight
    return ceil(lineHeight * self.displayScale) / self.displayScale
  }

  private var icon: Image {
    let renderer = ImageRenderer(
      content: Text(verbatim: initials(from: self.name))
        .foregroundStyle(.black)
        .font(.body)
        .fontDesign(.rounded)
        .fontWeight(.semibold)
        .environment(\.dynamicTypeSize, self.dynamicTypeSize)
    )
    renderer.scale = self.displayScale

    guard let image = renderer.uiImage, image.size.width > 0, image.size.height > 0 else {
      return Image(systemName: "person.crop.circle")
    }

    let side = self.iconSide
    let scale = min(1, side / max(image.size.width, image.size.height))
    let width = image.size.width * scale
    let height = image.size.height * scale
    let bounds = CGRect(x: (side - width) / 2, y: (side - height) / 2, width: width, height: height)

    let format = UIGraphicsImageRendererFormat()
    format.scale = self.displayScale
    let square = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format)
      .image { _ in image.draw(in: bounds) }
    return Image(uiImage: square.withRenderingMode(.alwaysTemplate))
  }
}
