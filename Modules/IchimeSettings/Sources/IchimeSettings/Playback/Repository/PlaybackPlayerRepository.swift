import Foundation
import ObservableDefaults

@ObservableDefaults @MainActor public final class PlaybackPlayerRepository {
  // MARK: Properties

  @DefaultsKey(userDefaultsKey: "playbackPlayer")
  private var value: PlaybackPlayer = .system

  // MARK: Functions

  public func get() -> PlaybackPlayer { self.value }

  public func update(_ value: PlaybackPlayer) { self.value = value }
}
