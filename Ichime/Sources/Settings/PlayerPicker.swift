import IchimeSettings
import SwiftUI

struct PlayerPicker: View {
  // MARK: SwiftUI Properties

  @Environment(PlaybackPlayerRepository.self) private var playbackPlayerRepository

  // MARK: Content Properties

  var body: some View {
    CheckmarkedPicker(
      "Плеер",
      selection: Binding(
        get: { self.playbackPlayerRepository.get() },
        set: { value in
          withAnimation {
            self.playbackPlayerRepository.update(value)
          }
        },
      ),
    ) {
      ForEach(PlaybackPlayer.allCases, id: \.self) { player in
        Text(player.title).tag(player)
      }
    } currentValueLabel: {
      Text(self.playbackPlayerRepository.get().title)
    }
    #if os(tvOS)
      .pickerStyle(.navigationLink)
    #endif
  }
}

extension PlaybackPlayer {
  fileprivate var title: LocalizedStringKey {
    switch self {
    case .infuse: "Infuse"
    case .vlc: "VLC"
    case .vidHub: "VidHub"
    case .senPlayer: "SenPlayer"
    case .system: "Системный плеер"
    #if os(iOS)
      case .browser: "Браузер"
    #endif
    }
  }
}

#Preview {
  NavigationStack {
    Form {
      PlayerPicker()
    }
  }
  .environment(PlaybackPlayerRepository(userDefaults: UserDefaults(suiteName: "PlayerPickerPreview") ?? .standard))
}
