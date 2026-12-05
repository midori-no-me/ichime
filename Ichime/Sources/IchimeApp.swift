import SwiftUI

enum Website: String, CaseIterable {
  case anime365
  case hentai365

  // MARK: Computed Properties

  var title: String {
    switch self {
    case .anime365: "Anime 365"
    case .hentai365: "Hentai 365"
    }
  }
}

@main
struct IchimeApp: App {
  private let anime365BaseURLRepository: Anime365BaseURLRepository = .init()
  private let hentai365BaseURLRepository: Hentai365BaseURLRepository = .init()

  // MARK: Computed Properties

  var body: some Scene {
    WindowGroup {
      WebsiteContentView(
        anime365BaseURLRepository: anime365BaseURLRepository,
        hentai365BaseURLRepository: hentai365BaseURLRepository,
      )
    }
  }
}

private struct WebsiteContentView: View {
  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedWebsite") private var selectedWebsite: Website = .anime365

  // MARK: Content Properties

  var body: some View {
    switch self.selectedWebsite {
    case .anime365:
      Anime365ContentView(
        anime365BaseURLRepository: anime365BaseURLRepository,
        hentai365BaseURLRepository: hentai365BaseURLRepository,
        selectedWebsite: self.$selectedWebsite,
      )
    case .hentai365:
      Hentai365ContentView(
        anime365BaseURLRepository: anime365BaseURLRepository,
        hentai365BaseURLRepository: hentai365BaseURLRepository,
        selectedWebsite: self.$selectedWebsite,
      )
    }
  }
}
