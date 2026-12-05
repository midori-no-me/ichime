import SwiftUI

enum Website: String, CaseIterable {
  case anime365
  case hentai365

  var title: String {
    switch self {
    case .anime365: "Anime 365"
    case .hentai365: "Hentai 365"
    }
  }
}

@main
struct IchimeApp: App {
  var body: some Scene {
    WindowGroup {
      WebsiteContentView()
    }
  }
}

private struct WebsiteContentView: View {
  @AppStorage("selectedWebsite") private var selectedWebsite: Website = .anime365

  var body: some View {
    switch self.selectedWebsite {
    case .anime365:
      Anime365ContentView(selectedWebsite: self.$selectedWebsite)
    case .hentai365:
      Hentai365ContentView(selectedWebsite: self.$selectedWebsite)
    }
  }
}
