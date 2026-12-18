public enum Website: String, CaseIterable {
  case anime365
  case hentai365

  // MARK: Computed Properties

  public var title: String {
    switch self {
    case .anime365: "Anime 365"
    case .hentai365: "Hentai 365"
    }
  }
}
