import SwiftUI

struct NetworkAwareAsyncImage<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(\.selectImageURL) private var selectImageURL

  // MARK: Properties

  private let url: URL?
  private let reducedQualityURL: URL?
  private let scale: CGFloat
  private let transaction: Transaction
  @ViewBuilder private let content: (AsyncImagePhase) -> Content

  // MARK: Lifecycle

  init(
    url: URL?,
    reducedQualityURL: URL?,
    scale: CGFloat = 1,
    transaction: Transaction = Transaction(),
    @ViewBuilder content: @escaping (AsyncImagePhase) -> Content,
  ) {
    self.url = url
    self.reducedQualityURL = reducedQualityURL
    self.scale = scale
    self.transaction = transaction
    self.content = content
  }

  // MARK: Content Properties

  var body: some View {
    AsyncImage(
      url: self.selectImageURL(self.url, self.reducedQualityURL),
      scale: self.scale,
      transaction: self.transaction,
      content: self.content,
    )
  }
}
