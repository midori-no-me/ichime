import IchimeAuthSession
import IchimeCore
import IchimeSettings
import IchimeShowEpisode
import SwiftUI

struct WatchedConfirmationAlert: ViewModifier {
  // MARK: Nested Types

  enum Source {
    case startup
    case live
  }

  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(EpisodeTranslationService.self) private var episodeTranslationService
  @Environment(.authSession) private var authSession
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(.markAsWatchedPreferenceRepository) private var markAsWatchedPreferenceRepository
  @Environment(.pendingWatchedConfirmationRepository) private var pendingWatchedConfirmationRepository

  @State private var didRestoreConfirmation = false
  @State private var restoredConfirmation: PendingWatchedConfirmationRepository.Entry?
  @State private var showsConfirmation = false
  @State private var isMarkingWatched = false
  @State private var markWatchedError: (any Error)?

  // MARK: Properties

  let source: Source

  // MARK: Computed Properties

  private var confirmation: PendingWatchedConfirmationRepository.Entry? {
    guard self.authSession.currentUser != nil, !self.isMarkingWatched, self.markWatchedError == nil,
      self.markAsWatchedPreferenceRepository.get() == .automatic,
      let entry = self.pendingWatchedConfirmationRepository.entry
    else { return nil }

    switch self.source {
    case .startup: return entry == self.restoredConfirmation ? entry : nil
    case .live: return entry
    }
  }

  // MARK: Content Methods

  func body(content: Content) -> some View {
    let confirmation = self.confirmation

    content
      .onChange(of: self.pendingWatchedConfirmationRepository.entry, initial: true) { _, entry in
        guard self.source == .startup else { return }

        if !self.didRestoreConfirmation {
          self.didRestoreConfirmation = true
          if self.markAsWatchedPreferenceRepository.get() == .automatic {
            self.restoredConfirmation = entry
          }
        }
        else if self.restoredConfirmation != entry {
          self.restoredConfirmation = nil
        }
      }
      .onChange(of: confirmation, initial: true) { _, entry in
        self.showsConfirmation = entry != nil
      }
      .alert(
        confirmation?.episodeLabel ?? "",
        isPresented: self.$showsConfirmation,
        presenting: confirmation,
      ) { entry in
        Button("Отметить просмотренным") {
          self.isMarkingWatched = true
          Task { await self.markWatched(entry) }
        }

        Button(role: .close) {
          if self.pendingWatchedConfirmationRepository.entry == entry {
            self.pendingWatchedConfirmationRepository.entry = nil
          }
        }
      } message: { entry in
        Text(verbatim: entry.showTitle)
      }
      .alert(
        "Не удалось отметить просмотренным",
        isPresented: Binding(
          get: { self.markWatchedError != nil },
          set: { if !$0 { self.markWatchedError = nil } },
        ),
        presenting: self.markWatchedError,
      ) { _ in
        Button(role: .close) {}
      } message: { error in
        let presentation = ErrorPresentation(error)
        Text(verbatim: [presentation.title, presentation.failureReason].compactMap { $0 }.joined(separator: "\n\n"))
      }
  }

  // MARK: Functions

  private func markWatched(_ entry: PendingWatchedConfirmationRepository.Entry) async {
    defer { self.isMarkingWatched = false }

    guard self.pendingWatchedConfirmationRepository.entry == entry else { return }

    do {
      try await self.episodeTranslationService.markWatched(
        translationID: entry.translationID,
        baseURL: self.websiteBaseURLs[self.activeWebsite],
      )
      self.pendingWatchedConfirmationRepository.complete(entry)
    }
    catch {
      self.markWatchedError = error
    }
  }
}
