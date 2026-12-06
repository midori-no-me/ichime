import Foundation
import IchimeSettings
import OrderedCollections
import SwiftUI

struct Hentai365BaseURLSettingNavigationLink: View {
  let hentai365BaseURLRepository: Hentai365BaseURLRepository

  var body: some View {
    NavigationLink {
      Hentai365BaseURLView(repository: self.hentai365BaseURLRepository)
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
