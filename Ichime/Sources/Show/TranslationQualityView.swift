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
      translationID: self.translation.id,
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
    @Environment(PlaybackPlayerRepository.self) private var playbackPlayerRepository
    @Environment(MarkAsWatchedPreferenceRepository.self) private var markAsWatchedPreferenceRepository
    @Environment(PendingWatchedConfirmationRepository.self) private var pendingWatchedConfirmationRepository
    @Environment(Anime365BaseURLRepository.self) private var anime365BaseURLRepository
    @Environment(Hentai365BaseURLRepository.self) private var hentai365BaseURLRepository
    @Environment(\.openURL) private var openURL
    @Environment(\.preferredTitleLanguage) private var preferredTitleLanguage
    #if os(tvOS)
      @Environment(\.dismiss) private var dismiss
    #endif
    @State private var state: LoadState = .loading
    @State private var isOpeningInfuse = false
    @State private var showsInfuseOpenError = false

    // MARK: Properties

    let translationID: Int
    let showTitle: ShowTitle
    let episodeLabel: String
    let baseURL: URL
    let website: Website
    let episodeTranslationService: EpisodeTranslationService

    // MARK: Content Properties

    var body: some View {
      List {
        if case .loaded(let playback) = self.state, !playback.qualities.isEmpty {
          Section("Качество видео") {
            ForEach(playback.qualities) { quality in
              Button {
                self.openInInfuse(quality, playback: playback)
              } label: {
                QualityLabel(quality: quality)
              }
            }
          }

          Section {
            PlayerPicker()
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
      .alert("Не удалось открыть Infuse", isPresented: self.$showsInfuseOpenError) {
        Button(role: .close) {}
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

    private func openInInfuse(_ quality: EpisodeTranslationPlayback.Quality, playback: EpisodeTranslationPlayback) {
      guard self.playbackPlayerRepository.get() == .infuse, !self.isOpeningInfuse else { return }
      let title = self.showTitle.preferredTitle(using: self.preferredTitleLanguage)
      guard self.authSession.currentUser != nil,
        let url = InfuseURLBuilder.playbackURL(
          videoURL: quality.videoURL,
          subtitlesURL: playback.subtitlesURL ?? playback.subtitlesVTTURL,
          filename: "\(self.episodeLabel) • \(title)",
        )
      else {
        self.showsInfuseOpenError = true
        return
      }

      self.isOpeningInfuse = true
      self.openURL(url) { accepted in
        self.isOpeningInfuse = false

        if accepted {
          guard self.markAsWatchedPreferenceRepository.get() == .automatic else { return }
          self.pendingWatchedConfirmationRepository.entry = .init(
            showTitle: title,
            episodeLabel: self.episodeLabel,
            translationID: self.translationID,
          )
        }
        else {
          self.openURL(InfuseURLBuilder.appStoreURL) { openedStore in
            self.showsInfuseOpenError = !openedStore
          }
        }
      }
    }

    private func load() async {
      let state: LoadState
      do {
        let playback = try await self.episodeTranslationService.playback(
          translationID: self.translationID,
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

private struct QualityLabel: View {
  // MARK: SwiftUI Properties

  #if os(tvOS)
    @Environment(\.isFocused) private var isFocused
  #else
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  #endif

  // MARK: Properties

  let quality: EpisodeTranslationPlayback.Quality

  // MARK: Computed Properties

  private var showsHost: Bool {
    #if os(tvOS)
      true
    #else
      self.horizontalSizeClass == .regular
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    HStack {
      Text(verbatim: "\(self.quality.height)p")

      Spacer()

      if self.showsHost, let host = self.quality.videoURL.host() {
        Text(verbatim: host)
          .foregroundStyle(.secondary)
          #if os(tvOS)
            .opacity(self.isFocused ? 1 : 0)
          #endif
      }
    }
  }
}
