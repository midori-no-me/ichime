import Anime365Kit
import Foundation
import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShowEpisode
import InfuseKit
import OrderedCollections
import SenPlayerKit
import SwiftUI
import VLCKit
import VidHubKit
import VideoPlaybackKit

struct TranslationQualitySheet: View {
  // MARK: SwiftUI Properties

  #if !os(tvOS)
    @Environment(\.dismiss) private var dismiss
  #endif

  // MARK: Properties

  let translation: EpisodeTranslation
  let episodeLabel: String

  // MARK: Content Properties

  var body: some View {
    NavigationStack {
      TranslationQualityView(translation: self.translation, episodeLabel: self.episodeLabel)
        #if !os(tvOS)
          .toolbar {
            ToolbarItem(placement: .cancellationAction) {
              Button(role: .close) {
                self.dismiss()
              }
            }
          }
        #endif
    }
    .modifier(WatchedConfirmationAlert(source: .live))
  }
}

struct TranslationQualityView: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(.authSession) private var authSession
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let translation: EpisodeTranslation
  let episodeLabel: String

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.activeWebsite]

    QualityList(
      translation: self.translation,
      episodeLabel: self.episodeLabel,
      baseURL: baseURL,
    )
    .id(self.authSession.sessionID)
    .id(baseURL)
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.translationQuality(website: self.activeWebsite)))
    }
    .navigationTitle(Text(verbatim: self.translation.author))
    #if os(tvOS)
      .listStyle(.grouped)
    #else
      .listStyle(.insetGrouped)
      .navigationSubtitle(Text(verbatim: self.episodeLabel))
      .navigationBarTitleDisplayMode(.inline)
    #endif
  }
}

extension TranslationQualityView {
  fileprivate struct QualityList: View {
    // MARK: Nested Types

    private enum LoadState {
      case loading
      case loaded(EpisodeTranslationPlayback)
      case authenticationRequired
      case failed(any Error)
    }

    // MARK: SwiftUI Properties

    @Environment(EpisodeTranslationService.self) private var episodeTranslationService
    @Environment(.playbackPlayerRepository) private var playbackPlayerRepository
    #if os(tvOS)
      @Environment(\.dismiss) private var dismiss
    #endif
    @State private var state: LoadState = .loading
    @State private var playerOpening: PlayerOpening?
    @State private var metadata: EpisodeTranslationMetadata?

    // MARK: Properties

    let translation: EpisodeTranslation
    let episodeLabel: String
    let baseURL: URL

    // MARK: Content Properties

    var body: some View {
      List {
        if case .loaded(let playback) = self.state, !playback.qualities.isEmpty {
          let isHardsub =
            self.translation.isSubtitleTranslation
            && playback.subtitlesURL == nil
            && playback.subtitlesVTTURL == nil

          Section {
            ForEach(playback.qualities) { quality in
              QualityRow(
                quality: quality,
                playback: playback,
                translation: self.translation,
                episodeLabel: self.episodeLabel,
                baseURL: self.baseURL,
                loadMetadata: self.loadMetadata,
                playerOpening: self.$playerOpening,
              )
            }
          } header: {
            Text("Качество видео")
          } footer: {
            if isHardsub {
              Text("У этого перевода субтитры вшиты в видео (хардсаб).")
            }
          }

          Section {
            PlayerPicker()
          } footer: {
            switch self.playbackPlayerRepository.get() {
            case .infuse:
              Text(
                "Потребуется установка приложения Infuse. Если оно не установлено, откроется страница приложения в App Store."
              )
            case .vlc:
              Text("Потребуется приложение VLC. Если оно не установлено, откроется его страница в App Store.")
            case .vidHub:
              Text("Потребуется приложение VidHub. Если оно не установлено, откроется его страница в App Store.")
            case .senPlayer:
              Text("Потребуется приложение SenPlayer. Если оно не установлено, откроется его страница в App Store.")
            #if os(iOS)
              case .browser:
                Text("Плеер с сайта будет открыт в браузере. Может потребоваться авторизация на сайте.")
            #endif
            case .system where playback.subtitlesVTTURL != nil:
              Text("Будут использоваться субтитры в формате WebVTT.")
            default:
              EmptyView()
            }
          }
        }
        else {
          Color.clear
            .listRowBackground(Color.clear)
        }
      }
      .refreshable {
        await self.load()
      }
      .overlay {
        self.statusView
      }
      .onDisappear {
        self.playerOpening?.task.cancel()
      }
      .task {
        if case .loading = self.state {
          await self.load()
        }
      }
    }

    @ViewBuilder
    private var statusView: some View {
      switch self.state {
      case .loading:
        ProgressView()
          #if os(tvOS)
            .focusable()
          #endif
      case .authenticationRequired:
        ContentUnavailableView {
          Label("Требуется авторизация", systemImage: "person.crop.circle.badge.exclamationmark")
        } description: {
          Text("Для просмотра эпизодов нужен аккаунт с активной премиум-подпиской.")
        } actions: {
          NavigationLink("Войти") {
            SignInSheet(
              showsCloseButton: false
            )
          }
        }
      case .failed(let error):
        ErrorContentUnavailableView(error) {
          Button("Обновить", action: self.retry)
        }
      case .loaded(let playback):
        if playback.qualities.isEmpty {
          ContentUnavailableView {
            Label("Ничего не нашлось", systemImage: "film")
          } description: {
            Text("Возможно, этот перевод удален, поэтому не удалось найти видео.")
          } actions: {
            Button("Обновить", action: self.retry)
            #if os(tvOS)
              Button("Назад") {
                self.dismiss()
              }
            #endif
          }
        }
      }
    }

    // MARK: Functions

    private func retry() {
      withAnimation {
        self.state = .loading
      }
      Task {
        await self.load()
      }
    }

    private func loadMetadata() async -> EpisodeTranslationMetadata? {
      if let metadata = self.metadata {
        return metadata
      }

      let metadata = await self.episodeTranslationService.metadata(for: self.translation, baseURL: self.baseURL)
      guard !Task.isCancelled else { return nil }

      self.metadata = metadata
      return metadata
    }

    private func load() async {
      let state: LoadState
      do {
        let playback = try await self.episodeTranslationService.playback(
          translationID: self.translation.id,
          baseURL: self.baseURL,
        )
        state = .loaded(playback)
      }
      catch EpisodeTranslationService.PlaybackError.authenticationRequired {
        state = .authenticationRequired
      }
      catch {
        state = .failed(error)
      }

      guard !Task.isCancelled else { return }

      withAnimation {
        self.state = state
      }
    }
  }
}

private struct PlayerOpening {
  let qualityID: EpisodeTranslationPlayback.Quality.ID
  let task: Task<Void, Never>
}

private struct QualityRow: View {
  // MARK: Nested Types

  private struct SystemPlayerOpenError: LocalizedError {
    var errorDescription: String? { String(localized: "Не удалось подготовить видео к воспроизведению.") }
  }

  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(EpisodeTranslationService.self) private var episodeTranslationService
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(.authSession) private var authSession
  @Environment(.playbackPlayerRepository) private var playbackPlayerRepository
  @Environment(.markAsWatchedPreferenceRepository) private var markAsWatchedPreferenceRepository
  @Environment(.pendingWatchedConfirmationRepository) private var pendingWatchedConfirmationRepository
  @Environment(\.openURL) private var openURL
  @Environment(.openVideo) private var openVideo
  @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder
  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  #endif
  @State private var playerOpenError: (title: String, error: any Error)?

  // MARK: Properties

  let quality: EpisodeTranslationPlayback.Quality
  let playback: EpisodeTranslationPlayback
  let translation: EpisodeTranslation
  let episodeLabel: String
  let baseURL: URL

  let loadMetadata: @MainActor () async -> EpisodeTranslationMetadata?

  @Binding var playerOpening: PlayerOpening?

  // MARK: Computed Properties

  private var showsHost: Bool {
    #if os(tvOS)
      true
    #else
      self.horizontalSizeClass == .regular
    #endif
  }

  private var isOpeningPlayer: Bool { self.playerOpening?.qualityID == self.quality.id }

  // MARK: Content Properties

  var body: some View {
    Button {
      self.openPlayback()
    } label: {
      HStack {
        Text(verbatim: "\(self.quality.height)p")

        Spacer()

        if self.showsHost, let host = self.quality.videoURL.host() {
          HostLabel(host: host)
            .opacity(self.isOpeningPlayer ? 0 : 1)
            .accessibilityHidden(self.isOpeningPlayer)
        }
      }
      .overlay(alignment: .trailing) {
        if self.isOpeningPlayer {
          ProgressView()
            .accessibilityLabel("Открытие плеера")
            .allowsHitTesting(false)
        }
      }
    }
    .alert(
      self.playerOpenError?.title ?? "",
      isPresented: Binding(
        get: { self.playerOpenError != nil },
        set: { if !$0 { self.playerOpenError = nil } },
      ),
      presenting: self.playerOpenError?.error,
    ) { _ in
      Button(role: .close) {}
    } message: { error in
      let presentation = ErrorPresentation(error)
      Text(verbatim: [presentation.title, presentation.failureReason].compactMap { $0 }.joined(separator: "\n\n"))
    }
  }

  // MARK: Functions

  private func openPlayback() {
    guard self.playerOpening == nil else { return }

    let player = self.playbackPlayerRepository.get()
    self.reportAnalyticsEvent(
      .translationPlay(
        player: player,
        website: self.activeWebsite,
        translationLanguage: self.translation.typeLang?.rawValue,
        translationKind: self.translation.typeKind?.rawValue,
        videoHeight: self.quality.height,
      )
    )

    let sessionID = self.authSession.sessionID
    let task = Task {
      #if os(iOS)
        let metadata = player == .browser ? nil : await self.loadMetadata()
      #else
        let metadata = await self.loadMetadata()
      #endif
      guard !Task.isCancelled, self.authSession.sessionID == sessionID else {
        self.playerOpening = nil
        return
      }

      await self.openPlayback(in: player, metadata: metadata)
    }
    withAnimation {
      self.playerOpening = PlayerOpening(qualityID: self.quality.id, task: task)
    }
  }

  private func openPlayback(in player: PlaybackPlayer, metadata: EpisodeTranslationMetadata?) async {
    let title = metadata?.preferredShowTitle(using: self.preferredTitleLanguageOrder)
    let episodeLabel = metadata?.episodeLabel ?? self.episodeLabel
    let filename = title.map { "\(episodeLabel) • \($0)" } ?? episodeLabel
    let subtitlesURL = self.playback.subtitlesURL ?? self.playback.subtitlesVTTURL

    switch player {
    case .infuse:
      await self.openInInfuse(filename: filename, showTitle: title, episodeLabel: episodeLabel)
    case .vlc:
      self.openExternalPlayer(
        VLCURLBuilder.playbackURL(videoURL: self.quality.videoURL, subtitlesURL: subtitlesURL),
        appStoreURL: VLCURLBuilder.appStoreURL,
        errorTitle: String(localized: "Не удалось открыть VLC"),
        showTitle: title,
        episodeLabel: episodeLabel,
      )
    case .vidHub:
      self.openExternalPlayer(
        VidHubURLBuilder.playbackURL(videoURL: self.quality.videoURL, subtitlesURL: subtitlesURL, filename: filename),
        appStoreURL: VidHubURLBuilder.appStoreURL,
        errorTitle: String(localized: "Не удалось открыть VidHub"),
        showTitle: title,
        episodeLabel: episodeLabel,
      )
    case .senPlayer:
      self.openExternalPlayer(
        SenPlayerURLBuilder.playbackURL(videoURL: self.quality.videoURL, subtitlesURL: subtitlesURL, name: filename),
        appStoreURL: SenPlayerURLBuilder.appStoreURL,
        errorTitle: String(localized: "Не удалось открыть SenPlayer"),
        showTitle: title,
        episodeLabel: episodeLabel,
      )
    case .system:
      self.openInSystemPlayer(
        metadata: .init(
          title: title,
          subtitle: metadata?.episodeSubtitle(fallbackLabel: self.episodeLabel) ?? self.episodeLabel,
          artworkURL: metadata?.posterURL,
          description: metadata?.description,
          genre: metadata.flatMap { $0.genres.isEmpty ? nil : $0.genres.joined(separator: ", ") },
          releaseYear: metadata?.year,
        )
      )
    #if os(iOS)
      case .browser:
        self.openInBrowser()
    #endif
    }
  }

  private func openInSystemPlayer(metadata: OpenVideoAction.Metadata) {
    let sessionID = self.authSession.sessionID
    let authSession = self.authSession
    let preference = self.markAsWatchedPreferenceRepository
    let service = self.episodeTranslationService
    let repository = self.pendingWatchedConfirmationRepository
    let translationID = self.translation.id
    let baseURL = self.baseURL

    self.openVideo(
      self.quality.videoURL,
      metadata: metadata,
      subtitlesVTTURL: self.playback.subtitlesVTTURL,
      subtitlesLanguage: self.translation.typeLang?.rawValue,
      progressMilestone: .init(fraction: 0.8) {
        guard authSession.sessionID == sessionID, preference.get() == .automatic else { return }

        do {
          try await service.markWatched(translationID: translationID, baseURL: baseURL)
          guard authSession.sessionID == sessionID else { return }

          repository.complete(translationID: translationID)
        }
        catch {
          return
        }
      },
      showsSkipIntroButton: true,
      completion: { presented in
        self.playerOpening = nil
        if !presented {
          self.playerOpenError = (String(localized: "Не удалось открыть системный плеер"), SystemPlayerOpenError())
        }
      },
    )
  }

  private func openInInfuse(filename: String, showTitle: String?, episodeLabel: String) async {
    var hostedSubtitle: (server: InfuseSubtitleServer, url: URL)?
    let errorTitle = String(localized: "Не удалось открыть Infuse")

    let url: URL
    do {
      guard self.authSession.currentUser != nil else {
        throw EpisodeTranslationService.PlaybackError.authenticationRequired
      }

      if let subtitleURL = self.playback.subtitlesURL ?? self.playback.subtitlesVTTURL {
        hostedSubtitle = try await InfuseSubtitleServer.serve(
          sourceURL: subtitleURL,
          translationName: self.translation.author,
          fallbackFormat: self.playback.subtitlesURL == nil ? .vtt : .ass,
        )
      }
      try Task.checkCancellation()
      guard
        let playbackURL = InfuseURLBuilder.playbackURL(
          videoURL: self.quality.videoURL,
          subtitlesURL: hostedSubtitle?.url,
          filename: filename,
        )
      else { throw URLError(.badURL) }

      url = playbackURL
    }
    catch {
      hostedSubtitle?.server.stop()
      self.playerOpening = nil
      if !Task.isCancelled {
        self.playerOpenError = (errorTitle, error)
      }
      return
    }

    self.openURL(url) { [subtitleServer = hostedSubtitle?.server] accepted in
      self.playerOpening = nil

      if accepted {
        self.saveWatchedConfirmation(showTitle: showTitle, episodeLabel: episodeLabel)
      }
      else {
        subtitleServer?.stop()
        self.openPlayerAppStore(InfuseURLBuilder.appStoreURL, errorTitle: errorTitle)
      }
    }
  }

  private func openExternalPlayer(
    _ url: URL?,
    appStoreURL: URL,
    errorTitle: String,
    showTitle: String?,
    episodeLabel: String,
  ) {
    guard let url else {
      self.playerOpening = nil
      self.playerOpenError = (errorTitle, URLError(.badURL))
      return
    }

    self.openURL(url) { accepted in
      self.playerOpening = nil
      if accepted {
        self.saveWatchedConfirmation(showTitle: showTitle, episodeLabel: episodeLabel)
      }
      else {
        self.openPlayerAppStore(appStoreURL, errorTitle: errorTitle)
      }
    }
  }

  #if os(iOS)
    private func openInBrowser() {
      let url = translationEmbedURL(baseURL: self.baseURL, translationID: self.translation.id)
      self.openURL(url) { _ in
        self.playerOpening = nil
      }
    }
  #endif

  private func saveWatchedConfirmation(showTitle: String?, episodeLabel: String) {
    guard self.markAsWatchedPreferenceRepository.get() == .automatic else { return }

    self.pendingWatchedConfirmationRepository.entry = .init(
      showTitle: showTitle ?? String(localized: "Отметить серию просмотренной?"),
      episodeLabel: episodeLabel,
      translationID: self.translation.id,
    )
  }

  private func openPlayerAppStore(_ url: URL, errorTitle: String) {
    self.openURL(url) { openedStore in
      if !openedStore {
        self.playerOpenError = (errorTitle, URLError(.unsupportedURL))
      }
    }
  }
}

private struct HostLabel: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #endif

  // MARK: Properties

  let host: String

  // MARK: Content Properties

  var body: some View {
    Text(verbatim: self.host)
      .foregroundStyle(.secondary)
      #if os(tvOS)
        .opacity(self.isFocused ? 1 : 0)
      #endif
  }
}
