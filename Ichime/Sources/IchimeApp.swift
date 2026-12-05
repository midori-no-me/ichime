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

  // MARK: Functions

  @MainActor
  func baseURL(anime365: Anime365BaseURLRepository, hentai365: Hentai365BaseURLRepository) -> URL {
    switch self {
    case .anime365: anime365.baseURL
    case .hentai365: hentai365.baseURL
    }
  }
}

@main
struct IchimeApp: App {
  // MARK: SwiftUI Properties

  @State private var authSession = AuthSession.animated()

  // MARK: Properties

  private let anime365BaseURLRepository: Anime365BaseURLRepository = .init()
  private let hentai365BaseURLRepository: Hentai365BaseURLRepository = .init()

  // MARK: Computed Properties

  var body: some Scene {
    WindowGroup {
      WebsiteContentView(
        anime365BaseURLRepository: self.anime365BaseURLRepository,
        hentai365BaseURLRepository: self.hentai365BaseURLRepository,
        authSession: self.authSession,
      )
    }
  }
}

extension AuthSession {
  fileprivate static func animated() -> AuthSession {
    AuthSession { update in
      withAnimation {
        update()
      }
    }
  }
}

private struct WebsiteContentView: View {
  // MARK: Nested Types

  private struct AuthRefresh: Equatable {
    let baseURL: URL
    let state: AuthSession.State
  }

  // MARK: SwiftUI Properties

  @AppStorage("lastSelectedWebsite") private var selectedWebsite: Website = .anime365

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let authSession: AuthSession

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.selectedWebsite.baseURL(
      anime365: self.anime365BaseURLRepository,
      hentai365: self.hentai365BaseURLRepository,
    )
    let refresh = AuthRefresh(baseURL: baseURL, state: self.authSession.state)
    Group {
      switch self.selectedWebsite {
      case .anime365:
        Anime365ContentView(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          authSession: self.authSession,
          selectedWebsite: self.$selectedWebsite,
        )
      case .hentai365:
        Hentai365ContentView(
          anime365BaseURLRepository: self.anime365BaseURLRepository,
          hentai365BaseURLRepository: self.hentai365BaseURLRepository,
          authSession: self.authSession,
          selectedWebsite: self.$selectedWebsite,
        )
      }
    }
    .task(id: refresh) {
      guard !Task.isCancelled else { return }
      switch refresh.state {
      case .restoring:
        self.authSession.restore()
      case .signedIn:
        try? await self.authSession.refresh(baseURL: refresh.baseURL)
      case .signedOut, .unavailable:
        break
      }
    }
  }
}
