import Foundation
import IchimeSettings
import OrderedCollections
import SwiftUI

struct Anime365BaseURLSettingNavigationLink: View {
  // MARK: SwiftUI Properties

  @Environment(Anime365BaseURLRepository.self) private var anime365BaseURLRepository

  // MARK: Content Properties

  var body: some View {
    NavigationLink {
      Anime365BaseURLView(baseURL: self.anime365BaseURLRepository.baseURL)
    } label: {
      HStack {
        Text(verbatim: "Anime 365")

        Spacer()

        Text(verbatim: self.anime365BaseURLRepository.baseURL.host() ?? "")
          .foregroundStyle(.secondary)
      }
    }
  }
}
