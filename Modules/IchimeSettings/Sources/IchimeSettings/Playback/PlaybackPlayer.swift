public enum PlaybackPlayer: String, CaseIterable, Sendable {
  case infuse
  case system
  #if os(iOS)
    case browser
  #endif
}
