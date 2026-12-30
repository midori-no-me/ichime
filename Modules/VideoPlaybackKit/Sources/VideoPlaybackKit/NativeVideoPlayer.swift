import AVKit
import Combine
import OSLog
import UIKit

@MainActor final class NativeVideoPlayer: NSObject, ObservableObject, @preconcurrency AVPlayerViewControllerDelegate {
  // MARK: Nested Types

  #if os(iOS)
    private struct PlaybackPosition {
      let time: CMTime
      let rate: Float
      let subtitlesEnabled: Bool
    }
  #endif

  // MARK: Static Properties

  private static let logger = Logger(subsystem: "VideoPlaybackKit", category: "HLS")

  // MARK: Properties

  weak var anchor: UIView?

  private let urlSession: URLSession
  private let player = AVPlayer()
  private var controller: AVPlayerViewController?
  private var isInPictureInPicture = false
  private var isPresenting = false
  private var audioSessionChange: Task<Void, Never>?
  private var progressMilestone: OpenVideoAction.ProgressMilestone?
  private var timeObserver: Any?
  private var artworkTask: Task<Void, Never>?
  private var preparationTask: Task<Void, Never>?
  private var subtitleSelectionObservation: NSKeyValueObservation?
  private var subtitleSelectionTask: Task<Void, Never>?
  private var stream: LocalHLSStream?
  #if os(iOS)
    private var airPlayMonitor: AirPlayRouteMonitor?
    private var airPlayAddress: String?
    private var airPlayTask: Task<Void, Never>?
    private var handoffPosition: PlaybackPosition?
    private var subtitleSelectionGroup: AVMediaSelectionGroup?
  #endif

  // MARK: Computed Properties

  private var presenter: UIViewController? {
    guard var presenter = self.anchor?.window?.rootViewController else { return nil }

    while let presented = presenter.presentedViewController {
      presenter = presented
    }
    guard !presenter.isBeingDismissed, !presenter.isBeingPresented else { return nil }

    return presenter
  }

  // MARK: Lifecycle

  init(urlSession: URLSession) {
    self.urlSession = urlSession
  }

  // MARK: Static Functions

  @concurrent private static func resourceData(
    from url: URL,
    session: URLSession,
  ) async throws -> Data {
    if url.isFileURL {
      return try Data(contentsOf: url)
    }
    let (data, response) = try await session.data(from: url)
    guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else {
      throw URLError(.badServerResponse)
    }

    return data
  }

  private static func loadSubtitles(_ url: URL?, urlSession: URLSession) async -> Data? {
    guard let url else { return nil }

    return try? await MP4RangeSource.subtitleData(from: url, urlSession: urlSession)
  }

  // MARK: Functions

  func open(
    _ url: URL,
    metadata: OpenVideoAction.Metadata,
    subtitles: OpenVideoAction.Subtitles?,
    progressMilestone: OpenVideoAction.ProgressMilestone?,
    showsSkipIntroButton: Bool,
    completion: @escaping @MainActor (Bool) -> Void,
  ) {
    guard !self.isPresenting, self.presenter != nil,
      url.isFileURL || url.scheme == "https" || url.scheme == "http"
    else {
      completion(false)
      return
    }

    self.preparationTask?.cancel()
    self.preparationTask = nil

    if url.pathExtension.lowercased() == "m3u8" {
      self.startHLS(
        url,
        metadata: metadata,
        progressMilestone: progressMilestone,
        showsSkipIntroButton: showsSkipIntroButton,
        completion: completion,
      )
      return
    }

    self.preparationTask = Task { [weak self, urlSession] in
      async let subtitleData = Self.loadSubtitles(subtitles?.url, urlSession: urlSession)
      let source = MP4RangeSource(url: url, urlSession: urlSession)
      var stream: LocalHLSStream?
      do {
        let movie = try await MP4Movie(source: source)
        let textTrack = await subtitleData.flatMap(HLSWebVTT.init)
        try Task.checkCancellation()
        let local = try LocalHLSStream(
          movie: movie,
          source: source,
          subtitles: textTrack,
          language: subtitles?.language,
        )
        stream = local
        let playlistURL = try await local.start()
        try Task.checkCancellation()
        guard let self else {
          local.stop()
          completion(false)
          return
        }

        self.preparationTask = nil
        self.startHLS(
          playlistURL,
          metadata: metadata,
          stream: local,
          progressMilestone: progressMilestone,
          showsSkipIntroButton: showsSkipIntroButton,
          completion: completion,
        )
      }
      catch {
        stream?.stop()
        if !Task.isCancelled {
          self?.preparationTask = nil
          Self.logger.error("Could not prepare local HLS: \(String(describing: error), privacy: .private)")
        }
        completion(false)
      }
    }
  }

  #if os(tvOS)
    func playerViewControllerDidEndDismissalTransition(_ playerViewController: AVPlayerViewController) {
      self.playerDidDismiss(playerViewController)
    }
  #endif

  func playerViewControllerWillStartPictureInPicture(_ playerViewController: AVPlayerViewController) {
    self.isInPictureInPicture = true
  }

  func playerViewController(
    _ playerViewController: AVPlayerViewController,
    failedToStartPictureInPictureWithError error: any Error,
  ) {
    self.isInPictureInPicture = false
    if playerViewController.presentingViewController == nil {
      self.playerDidDismiss(playerViewController)
    }
  }

  func playerViewControllerDidStopPictureInPicture(_ playerViewController: AVPlayerViewController) {
    self.isInPictureInPicture = false
    if playerViewController.presentingViewController == nil {
      self.playerDidDismiss(playerViewController)
    }
  }

  func playerViewController(
    _ playerViewController: AVPlayerViewController,
    restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void,
  ) {
    guard self.controller === playerViewController else {
      completionHandler(false)
      return
    }

    if playerViewController.presentingViewController != nil {
      completionHandler(true)
    }
    else if let presenter = self.presenter {
      self.present(playerViewController, from: presenter, completion: completionHandler)
    }
    else {
      completionHandler(false)
    }
  }

  private func startHLS(
    _ url: URL,
    metadata: OpenVideoAction.Metadata,
    stream: LocalHLSStream? = nil,
    progressMilestone: OpenVideoAction.ProgressMilestone?,
    showsSkipIntroButton: Bool,
    completion: @escaping @MainActor (Bool) -> Void,
  ) {
    guard !self.isPresenting, let presenter = self.presenter else {
      stream?.stop()
      completion(false)
      return
    }

    let controller = self.controller ?? self.makeController()
    self.controller = controller
    self.clearItem()
    self.stream = stream

    let item = AVPlayerItem(url: url)
    item.externalMetadata = metadata.items(overridesMissingFields: stream == nil)
    #if os(tvOS)
      controller.transportBarIncludesTitleView =
        metadata.title?.isEmpty == false || metadata.subtitle?.isEmpty == false || metadata.releaseYear != nil
      controller.transportBarCustomMenuItems = showsSkipIntroButton ? [self.makeSkipIntroAction()] : []
    #endif
    self.player.replaceCurrentItem(with: item)
    self.progressMilestone = progressMilestone
    self.loadArtwork(metadata, for: item)
    if stream?.hasSubtitles == true {
      self.selectSubtitlesWhenReady(for: item)
    }

    if progressMilestone != nil {
      let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
      self.timeObserver = self.player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
        MainActor.assumeIsolated {
          self?.updatePlayback(at: time.seconds)
        }
      }
    }

    let play: (Bool) -> Void = { [weak self, weak item] presented in
      completion(presented)
      guard presented else { return }

      Task { [weak self, weak item] in
        guard let self, let item, self.player.currentItem === item else { return }

        await self.setPlaybackAudioSessionActive(true).value
        guard self.player.currentItem === item else { return }

        self.player.play()
        #if os(iOS)
          if let stream {
            self.airPlayMonitor = AirPlayRouteMonitor(player: self.player) { [weak self, weak stream] route in
              guard let self, let stream, self.stream === stream else { return }

              self.updateAirPlay(route, stream: stream, loopbackURL: url, metadata: metadata)
            }
          }
        #endif
      }
    }

    if controller.presentingViewController != nil {
      play(true)
    }
    else {
      self.present(controller, from: presenter, completion: play)
    }
  }

  @discardableResult
  private func setPlaybackAudioSessionActive(_ active: Bool) -> Task<Void, Never> {
    // A previous dismissal must finish deactivating before the next playback starts.
    let previousChange = self.audioSessionChange
    let change = Task {
      await previousChange?.value
      let session = AVAudioSession.sharedInstance()
      if active {
        try? session.setCategory(.playback, mode: .moviePlayback)
        _ = try? await session.activate()
      }
      else {
        _ = try? await session.deactivate(options: .notifyOthersOnDeactivation)
      }
    }
    self.audioSessionChange = change
    return change
  }

  #if os(iOS)
    private func updateAirPlay(
      _ route: AirPlayRouteMonitor.Route,
      stream: LocalHLSStream,
      loopbackURL: URL,
      metadata: OpenVideoAction.Metadata,
    ) {
      let allowsExternalPlayback = route.wifiAddress != nil
      if self.player.allowsExternalPlayback != allowsExternalPlayback {
        self.player.allowsExternalPlayback = allowsExternalPlayback
      }
      let address = route.usesAirPlay ? route.wifiAddress : nil
      guard self.airPlayAddress != address else { return }

      self.airPlayTask?.cancel()
      if let previous = self.airPlayAddress {
        stream.stopListening(on: previous)
      }
      self.airPlayAddress = address

      self.airPlayTask = Task { [weak self, weak stream] in
        guard let stream else { return }

        let url: URL
        do {
          if let address {
            url = try await stream.start(on: address)
          }
          else {
            url = loopbackURL
          }
        }
        catch {
          guard !Task.isCancelled, let self, self.stream === stream else { return }

          self.player.allowsExternalPlayback = false
          await self.switchPlaybackURL(to: loopbackURL, metadata: metadata)
          return
        }

        guard !Task.isCancelled, let self, self.stream === stream else { return }

        await self.switchPlaybackURL(to: url, metadata: metadata)
      }
    }

    private func switchPlaybackURL(to url: URL, metadata: OpenVideoAction.Metadata) async {
      guard let previous = self.player.currentItem, (previous.asset as? AVURLAsset)?.url != url else { return }

      let rate = self.player.rate > 0 ? self.player.rate : self.player.defaultRate
      let position =
        self.handoffPosition
        ?? PlaybackPosition(
          time: self.player.currentTime(),
          rate: self.player.timeControlStatus == .paused ? 0 : rate,
          subtitlesEnabled: self.subtitleSelectionGroup.map {
            previous.currentMediaSelection.selectedMediaOption(in: $0) != nil
          } ?? true,
        )
      self.handoffPosition = position
      self.artworkTask?.cancel()
      self.subtitleSelectionObservation = nil
      self.subtitleSelectionTask?.cancel()
      self.subtitleSelectionGroup = nil

      self.player.pause()
      let item = AVPlayerItem(url: url)
      item.externalMetadata = previous.externalMetadata
      self.player.replaceCurrentItem(with: item)
      self.loadArtwork(metadata, for: item)
      if self.stream?.hasSubtitles == true {
        self.selectSubtitlesWhenReady(for: item, enabled: position.subtitlesEnabled)
      }

      if position.time.isNumeric, position.time > .zero {
        await self.player.seek(to: position.time, toleranceBefore: .zero, toleranceAfter: .zero)
      }
      guard !Task.isCancelled, self.player.currentItem === item else { return }

      self.handoffPosition = nil
      if position.rate > 0 { self.player.rate = position.rate }
    }
  #endif

  #if os(tvOS)
    private func makeSkipIntroAction() -> UIAction {
      UIAction(
        title: String(localized: "+90 s", bundle: .module),
        image: UIImage(systemName: "goforward.90"),
      ) { [weak self] _ in
        guard let player = self?.player, let item = player.currentItem, item.status == .readyToPlay else { return }

        let currentTime = player.currentTime()
        guard currentTime.isNumeric else { return }

        let target = currentTime + CMTime(value: 85, timescale: 1)
        let duration = item.duration
        let destination = duration.isNumeric ? min(target, duration) : target
        player.seek(to: destination, toleranceBefore: .zero, toleranceAfter: .zero)
      }
    }
  #endif

  private func makeController() -> AVPlayerViewController {
    let controller = AVPlayerViewController()
    controller.player = self.player
    controller.delegate = self
    controller.modalPresentationStyle = .fullScreen
    controller.allowsPictureInPicturePlayback = true
    #if !os(tvOS)
      let observer = VideoDismissalObserver { [weak self, weak controller] in
        guard let controller else { return }

        self?.playerDidDismiss(controller)
      }
      controller.addChild(observer)
      controller.view.addSubview(observer.view)
      observer.didMove(toParent: controller)
    #endif
    return controller
  }

  private func present(
    _ controller: AVPlayerViewController,
    from presenter: UIViewController,
    completion: @escaping (Bool) -> Void,
  ) {
    self.isPresenting = true
    presenter.present(controller, animated: true) { [weak self, weak controller] in
      self?.isPresenting = false
      completion(controller?.presentingViewController != nil)
    }
  }

  private func loadArtwork(_ metadata: OpenVideoAction.Metadata, for item: AVPlayerItem) {
    guard let url = metadata.artworkURL else { return }

    self.artworkTask = Task { [weak self, weak item, urlSession] in
      guard let data = try? await Self.resourceData(from: url, session: urlSession),
        !Task.isCancelled, let self, let item, self.player.currentItem === item,
        let artwork = UIImage(data: data)?.jpegData(compressionQuality: 0.85)
      else { return }

      item.externalMetadata = metadata.items(overridesMissingFields: self.stream == nil, artwork: artwork)
    }
  }

  private func selectSubtitlesWhenReady(for item: AVPlayerItem, enabled: Bool = true) {
    self.subtitleSelectionObservation = item.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
      Task { @MainActor in
        guard let self, self.player.currentItem === item, item.status == .readyToPlay,
          self.subtitleSelectionObservation != nil
        else { return }

        self.subtitleSelectionObservation = nil
        self.subtitleSelectionTask = Task { [weak self] in
          guard let group = try? await item.asset.loadMediaSelectionGroup(for: .legible),
            let self, !Task.isCancelled, self.player.currentItem === item
          else { return }

          item.select(enabled ? group.options.first : nil, in: group)
          #if os(iOS)
            self.subtitleSelectionGroup = group
          #endif
        }
      }
    }
  }

  private func updatePlayback(at time: TimeInterval) {
    guard let milestone = self.progressMilestone, let duration = self.player.currentItem?.duration.seconds,
      duration.isFinite, duration > 0, time.isFinite, time / duration >= milestone.fraction
    else { return }

    self.progressMilestone = nil
    Task { await milestone.action() }
  }

  private func clearItem() {
    #if os(iOS)
      self.airPlayMonitor?.stop()
      self.airPlayMonitor = nil
      self.airPlayTask?.cancel()
      self.airPlayTask = nil
      self.airPlayAddress = nil
      self.handoffPosition = nil
      self.subtitleSelectionGroup = nil
      self.player.allowsExternalPlayback = true
    #endif
    if let timeObserver = self.timeObserver {
      self.player.removeTimeObserver(timeObserver)
      self.timeObserver = nil
    }
    self.artworkTask?.cancel()
    self.artworkTask = nil
    self.subtitleSelectionObservation = nil
    self.subtitleSelectionTask?.cancel()
    self.subtitleSelectionTask = nil
    self.progressMilestone = nil
    self.player.pause()
    self.player.replaceCurrentItem(with: nil)
    self.stream?.stop()
    self.stream = nil
  }

  private func playerDidDismiss(_ controller: AVPlayerViewController) {
    guard self.controller === controller, !self.isInPictureInPicture else { return }

    self.clearItem()
    self.controller = nil
    if self.audioSessionChange != nil {
      self.setPlaybackAudioSessionActive(false)
    }
  }
}

#if !os(tvOS)
  @MainActor private final class VideoDismissalObserver: UIViewController {
    // MARK: Properties

    private let onDismiss: () -> Void

    // MARK: Lifecycle

    init(onDismiss: @escaping () -> Void) {
      self.onDismiss = onDismiss
      super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) { fatalError() }

    // MARK: Overridden Functions

    override func loadView() {
      self.view = UIView(frame: .zero)
      self.view.isUserInteractionEnabled = false
    }

    override func viewDidDisappear(_ animated: Bool) {
      super.viewDidDisappear(animated)
      guard let parent = self.parent, parent.isBeingDismissed || parent.presentingViewController == nil else { return }

      self.onDismiss()
    }
  }
#endif
