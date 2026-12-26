import IchimeAnalytics
import IchimeSettings
import SwiftUI

struct ImageThumbnailsSettingsView: View {
  // MARK: SwiftUI Properties

  @Environment(.imageQualityPreferenceRepository) private var imageQualityPreferenceRepository
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent

  // MARK: Content Properties

  var body: some View {
    Form {
      Section {
        CheckmarkedPicker(
          "Оригиналы миниатюр",
          selection: Binding(
            get: { self.imageQualityPreferenceRepository.get() },
            set: { self.imageQualityPreferenceRepository.update($0) },
          ),
        ) {
          Text("По умолчанию").tag(ImageQualityPreference.automatic)
          Text("Только по Wi-Fi").tag(ImageQualityPreference.wifiOnly)
          Text("Всегда").tag(ImageQualityPreference.always)
        }
        .pickerStyle(.inline)
        .labelsHidden()
      } header: {
        Text("Оригиналы миниатюр")
      } footer: {
        Text(
          "В каком качестве загружать миниатюры изображений, например, обложки тайтлов. В режиме «По умолчанию» оригиналы не загружаются при включенной экономии данных."
        )
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.settingsImageThumbnails))
    }
    .navigationTitle("Миниатюры")
    #if !os(tvOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}

#Preview {
  NavigationStack {
    ImageThumbnailsSettingsView()
  }
  .environment(
    ImageQualityPreferenceRepository(userDefaults: UserDefaults(suiteName: "ImageQualityPreview") ?? .standard)
  )
}
