import IchimeSettings
import Network
import SwiftUI

enum NetworkState {
  case unknown
  case unavailable
  case connected(isConstrained: Bool, usesWiFi: Bool)

  // MARK: Lifecycle

  init(path: NWPath) {
    if path.status == .satisfied {
      self = .connected(isConstrained: path.isConstrained, usesWiFi: path.usesInterfaceType(.wifi))
    }
    else {
      self = .unavailable
    }
  }
}

extension EnvironmentValues {
  @Entry var networkState: NetworkState = .unknown
  @Entry fileprivate var imageQualityPreferenceOverride: ImageQualityPreference?

  var selectImageURL: @MainActor (_ fullQuality: URL?, _ reducedQuality: URL?) -> URL? {
    let networkState = self.networkState
    let preferenceOverride = self.imageQualityPreferenceOverride
    let repository = self[ImageQualityPreferenceRepository.self]

    return { fullQuality, reducedQuality in
      let preference = preferenceOverride ?? repository?.get() ?? .automatic
      if preference == .always { return fullQuality }
      guard case .connected(let isConstrained, let usesWiFi) = networkState else { return nil }

      let usesReducedQuality = isConstrained || (preference == .wifiOnly && !usesWiFi)
      return usesReducedQuality ? reducedQuality : fullQuality
    }
  }
}

extension View {
  func imageQualityPreferenceOverride(_ preference: ImageQualityPreference) -> some View {
    self.environment(\.imageQualityPreferenceOverride, preference)
  }
}
