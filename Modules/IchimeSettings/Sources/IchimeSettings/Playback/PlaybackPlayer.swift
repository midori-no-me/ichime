public enum PlaybackPlayer: String, CaseIterable, Sendable {
  case infuse
  case vlc
  case vidHub
  case senPlayer
  case system
  #if os(iOS)
    case browser
  #endif
}
