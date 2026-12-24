import Anime365Kit
import Foundation
import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowEpisode
import InfuseKit
import SwiftUI

struct TranslationQualityView: View {
  // MARK: SwiftUI Properties

  @Environment(AuthSession.self) private var authSession
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs

  // MARK: Properties

  let translation: EpisodeTranslation
  let showTitle: ShowTitle
  let episodeLabel: String
  let website: Website
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    let baseURL = self.websiteBaseURLs[self.website]

    QualityList(
      translation: self.translation,
      showTitle: self.showTitle,
      episodeLabel: self.episodeLabel,
      baseURL: baseURL,
      website: self.website,
      episodeTranslationService: self.episodeTranslationService,
    )
    .id(self.authSession.sessionID)
    .id(baseURL)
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

    @Environment(AuthSession.self) private var authSession
    @Environment(Anime365BaseURLRepository.self) private var anime365BaseURLRepository
    @Environment(Hentai365BaseURLRepository.self) private var hentai365BaseURLRepository
    @Environment(PlaybackPlayerRepository.self) private var playbackPlayerRepository
    #if os(tvOS)
      @Environment(\.dismiss) private var dismiss
    #endif
    @State private var state: LoadState = .loading
    @State private var infuseOpening: InfuseOpening?

    // MARK: Properties

    let translation: EpisodeTranslation
    let showTitle: ShowTitle
    let episodeLabel: String
    let baseURL: URL
    let website: Website
    let episodeTranslationService: EpisodeTranslationService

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
                showTitle: self.showTitle,
                episodeLabel: self.episodeLabel,
                baseURL: self.baseURL,
                infuseOpening: self.$infuseOpening,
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
            #if os(iOS)
              case .browser:
                Text("Плеер с сайта будет открыт в браузере. Может потребоваться авторизация на сайте.")
            #endif
            case .system:
              Text(
                "Системный плеер может работать нестабильно: с зависаниями видео и рассинхроном видео- и аудио-дорожек."
              )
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
        self.infuseOpening?.task.cancel()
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
              anime365BaseURLRepository: self.anime365BaseURLRepository,
              hentai365BaseURLRepository: self.hentai365BaseURLRepository,
              authSession: self.authSession,
              website: self.website,
              showsCloseButton: false,
            )
          }
        }
      case .failed(let error):
        ErrorContentUnavailableView(error) {
          Button("Обновить") {
            withAnimation {
              self.state = .loading
            }
            Task {
              await self.load()
            }
          }
        }
      case .loaded(let playback):
        if playback.qualities.isEmpty {
          ContentUnavailableView {
            Label("Ничего не нашлось", systemImage: "film")
          } description: {
            Text("Возможно, этот перевод удален, поэтому не удалось найти видео.")
          } actions: {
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

private struct InfuseOpening {
  let qualityID: EpisodeTranslationPlayback.Quality.ID
  let task: Task<Void, Never>
}

private struct QualityRow: View {
  // MARK: SwiftUI Properties

  @Environment(AuthSession.self) private var authSession
  @Environment(PlaybackPlayerRepository.self) private var playbackPlayerRepository
  @Environment(MarkAsWatchedPreferenceRepository.self) private var markAsWatchedPreferenceRepository
  @Environment(PendingWatchedConfirmationRepository.self) private var pendingWatchedConfirmationRepository
  @Environment(\.openURL) private var openURL
  @Environment(\.preferredTitleLanguage) private var preferredTitleLanguage
  #if !os(tvOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  #endif
  @State private var infuseOpenError: (any Error)?

  // MARK: Properties

  let quality: EpisodeTranslationPlayback.Quality
  let playback: EpisodeTranslationPlayback
  let translation: EpisodeTranslation
  let showTitle: ShowTitle
  let episodeLabel: String
  let baseURL: URL

  @Binding var infuseOpening: InfuseOpening?

  // MARK: Computed Properties

  private var showsHost: Bool {
    #if os(tvOS)
      true
    #else
      self.horizontalSizeClass == .regular
    #endif
  }

  private var isOpeningInfuse: Bool { self.infuseOpening?.qualityID == self.quality.id }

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
            .opacity(self.isOpeningInfuse ? 0 : 1)
            .accessibilityHidden(self.isOpeningInfuse)
        }
      }
      .overlay(alignment: .trailing) {
        if self.isOpeningInfuse {
          ProgressView()
            .accessibilityLabel("Открытие Infuse")
            .allowsHitTesting(false)
        }
      }
    }
    .alert(
      "Не удалось открыть Infuse",
      isPresented: Binding(
        get: { self.infuseOpenError != nil },
        set: { if !$0 { self.infuseOpenError = nil } },
      ),
      presenting: self.infuseOpenError,
    ) { _ in
      Button(role: .close) {}
    } message: { error in
      let presentation = ErrorPresentation(error)
      Text(verbatim: [presentation.title, presentation.failureReason].compactMap { $0 }.joined(separator: "\n\n"))
    }
  }

  // MARK: Functions

  private func openPlayback() {
    guard self.infuseOpening == nil else { return }

    switch self.playbackPlayerRepository.get() {
    case .infuse:
      self.openInInfuse()
    case .system:
      break
    #if os(iOS)
      case .browser:
        self.openURL(translationEmbedURL(baseURL: self.baseURL, translationID: self.translation.id))
    #endif
    }
  }

  private func openInInfuse() {
    let task = Task { await self.prepareInfusePlayback() }
    withAnimation {
      self.infuseOpening = InfuseOpening(qualityID: self.quality.id, task: task)
    }
  }

  private func prepareInfusePlayback() async {
    var hostedSubtitle: (server: InfuseSubtitleServer, url: URL)?
    let title = self.showTitle.preferredTitle(using: self.preferredTitleLanguage)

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
          filename: "\(self.episodeLabel) • \(title)",
        )
      else { throw URLError(.badURL) }
      url = playbackURL
    }
    catch {
      hostedSubtitle?.server.stop()
      self.infuseOpening = nil
      if !Task.isCancelled {
        self.infuseOpenError = error
      }
      return
    }

    self.openURL(url) { [subtitleServer = hostedSubtitle?.server] accepted in
      self.infuseOpening = nil

      if accepted {
        guard self.markAsWatchedPreferenceRepository.get() == .automatic else { return }
        self.pendingWatchedConfirmationRepository.entry = .init(
          showTitle: title,
          episodeLabel: self.episodeLabel,
          translationID: self.translation.id,
        )
      }
      else {
        subtitleServer?.stop()
        self.openInfuseAppStore()
      }
    }
  }

  private func openInfuseAppStore() {
    self.openURL(InfuseURLBuilder.appStoreURL) { openedStore in
      if !openedStore {
        self.infuseOpenError = URLError(.unsupportedURL)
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
