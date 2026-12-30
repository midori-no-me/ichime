import AVFoundation

extension OpenVideoAction.Metadata {
  @MainActor
  func items(overridesMissingFields: Bool, artwork: Data? = nil) -> [AVMetadataItem] {
    let releaseYear = self.releaseYear.map(String.init)
    let strings: [(AVMetadataIdentifier, String?)] = [
      (.commonIdentifierTitle, self.title),
      (.iTunesMetadataTrackSubTitle, self.subtitle),
      (.commonIdentifierDescription, self.description),
      (.quickTimeMetadataGenre, self.genre),
      (.iTunesMetadataContentRating, self.contentRating),
      (.commonIdentifierCreationDate, releaseYear),
      (.iTunesMetadataReleaseDate, releaseYear),
      (.commonIdentifierArtist, nil),
      (.commonIdentifierAlbumName, nil),
    ]
    // Empty overrides mask embedded metadata in externally supplied HLS streams.
    var items: [AVMetadataItem] = strings.compactMap { identifier, value in
      guard overridesMissingFields || value?.isEmpty == false else { return nil }

      return Self.item(identifier, value: (value ?? "") as NSString)
    }
    if artwork != nil || overridesMissingFields {
      items.append(Self.item(.commonIdentifierArtwork, value: (artwork ?? Data()) as NSData))
    }
    return items
  }

  private static func item(_ identifier: AVMetadataIdentifier, value: NSCopying & NSObjectProtocol) -> AVMetadataItem {
    let item = AVMutableMetadataItem()
    item.identifier = identifier
    item.value = value
    item.extendedLanguageTag = "und"
    return item.copy() as! AVMetadataItem
  }
}
