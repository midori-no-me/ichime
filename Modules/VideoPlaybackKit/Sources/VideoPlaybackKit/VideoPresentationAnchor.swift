import SwiftUI

struct VideoPresentationAnchor: UIViewRepresentable {
  // MARK: Properties

  let player: NativeVideoPlayer

  // MARK: Functions

  func makeUIView(context _: Context) -> UIView {
    let view = UIView()
    view.isUserInteractionEnabled = false
    self.player.anchor = view
    return view
  }

  func updateUIView(_: UIView, context _: Context) {}
}
