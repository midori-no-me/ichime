import Foundation
import IchimeSettings
import OrderedCollections
import SwiftUI

struct Hentai365BaseURLSettingNavigationLink: View {
  // MARK: SwiftUI Properties

  @Environment(Hentai365BaseURLRepository.self) private var hentai365BaseURLRepository

  // MARK: Content Properties

  var body: some View {
    NavigationLink {
      Hentai365BaseURLView(baseURL: self.hentai365BaseURLRepository.baseURL)
    } label: {
      HStack {
        Text(verbatim: "Hentai 365")

        Spacer()

        Text(verbatim: self.hentai365BaseURLRepository.baseURL.host() ?? "")
          .foregroundStyle(.secondary)
      }
    }
  }
}
