import Foundation
import IchimeSettings
import OrderedCollections
import SwiftUI

struct Anime365BaseURLSettingNavigationLink: View {
  let anime365BaseURLRepository: Anime365BaseURLRepository

  var body: some View {
    NavigationLink {
      Anime365BaseURLView(repository: self.anime365BaseURLRepository)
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
