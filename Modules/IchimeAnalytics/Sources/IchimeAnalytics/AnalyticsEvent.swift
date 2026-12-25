import IchimeCore
import IchimeSettings

public enum AnalyticsEvent {
  case screenView(Screen)
  case translationPlay(
    player: PlaybackPlayer,
    website: Website,
    translationLanguage: String?,
    translationKind: String?,
    videoHeight: Int,
  )
}
