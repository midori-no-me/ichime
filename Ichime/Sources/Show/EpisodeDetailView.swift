import IchimeAnalytics
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowEpisode
import OrderedCollections
import SwiftUI

struct EpisodeDetailSheet: View {
  // MARK: Properties

  let episodeID: Int
  let episodeLabel: String
  let showTitle: ShowTitle
  let website: Website
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    NavigationStack {
      EpisodeDetailView(
        episodeID: self.episodeID,
        episodeLabel: self.episodeLabel,
        showTitle: self.showTitle,
        website: self.website,
        episodeTranslationService: self.episodeTranslationService,
      )
    }
    .modifier(
      WatchedConfirmationAlert(
        source: .live,
        website: self.website,
        episodeTranslationService: self.episodeTranslationService,
      )
    )
  }
}

struct EpisodeDetailView: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded([EpisodeTranslation], activeTypes: [EpisodeTranslationType])
    case failed(any Error)
  }

  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.dismiss) private var dismiss
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.activeEpisodeTranslationTypes) private var activeEpisodeTranslationTypes
  @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder
  @State private var state: LoadState = .loading

  // MARK: Properties

  let episodeID: Int
  let episodeLabel: String
  let showTitle: ShowTitle
  let website: Website
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Computed Properties

  private var activeTypes: [EpisodeTranslationType] {
    self.activeEpisodeTranslationTypes[self.website] ?? EpisodeTranslationType.allCases
  }

  private var translationSections: [(kind: EpisodeTranslation.Kind, translations: [EpisodeTranslation])] {
    guard case .loaded(let translations, _) = self.state else { return [] }
    let byKind = Dictionary(grouping: translations, by: \.kind)
    let sections = byKind.sorted { $0.key.title < $1.key.title }
    let activeTypes = self.activeTypes
    let visibleTypes = activeTypes.isEmpty ? EpisodeTranslationType.allCases : activeTypes
    return visibleTypes.flatMap { type in
      sections.filter { $0.key.preference == type }.map { (kind: $0.key, translations: $0.value) }
    }
  }

  // MARK: Content Properties

  var body: some View {
    let sections = self.translationSections
    let activeTypes = self.activeTypes

    List {
      if case .loaded = self.state {
        ForEach(sections, id: \.kind) { section in
          Section {
            ForEach(section.translations) { translation in
              NavigationLink {
                TranslationQualityView(
                  translation: translation,
                  episodeLabel: self.episodeLabel,
                  website: self.website,
                  episodeTranslationService: self.episodeTranslationService,
                )
              } label: {
                HStack {
                  Text(verbatim: translation.author)

                  Spacer()

                  Text(verbatim: self.qualityLabel(for: translation))
                    .foregroundStyle(.secondary)
                }
              }
            }
          } header: {
            Text(verbatim: section.kind.title)
          }
        }
      }
      else {
        Color.clear
          .listRowBackground(Color.clear)
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.episodeTranslations(website: self.website)))
    }
    .refreshable {
      await self.loadTranslations(activeTypes: activeTypes)
    }
    .overlay {
      self.statusView(hasVisibleTranslations: !sections.isEmpty)
    }
    .navigationTitle(Text(verbatim: self.episodeLabel))
    #if os(tvOS)
      .listStyle(.grouped)
    #else
      .listStyle(.insetGrouped)
      .navigationSubtitle(Text(verbatim: self.showTitle.preferredTitle(using: self.preferredTitleLanguageOrder)))
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button(role: .close) {
            self.dismiss()
          }
        }
      }
    #endif
    .task(id: activeTypes) {
      if case .loaded(_, let loadedTypes) = self.state, loadedTypes == activeTypes {
        return
      }

      withAnimation {
        self.state = .loading
      }
      await self.loadTranslations(activeTypes: activeTypes)
    }
  }

  @ViewBuilder
  private var unavailableActions: some View {
    #if os(tvOS)
      Button("Назад") {
        self.dismiss()
      }
    #endif
  }

  // MARK: Content Methods

  @ViewBuilder
  private func statusView(hasVisibleTranslations: Bool) -> some View {
    switch self.state {
    case .loading:
      ProgressView()
        #if os(tvOS)
          .focusable()
        #endif
    case .failed(let error):
      ErrorContentUnavailableView(error) {
        Button("Обновить") {
          withAnimation {
            self.state = .loading
          }
          Task {
            await self.loadTranslations(activeTypes: self.activeTypes)
          }
        }
        self.unavailableActions
      }
    case .loaded:
      if !hasVisibleTranslations {
        ContentUnavailableView {
          Label("Нет доступных переводов", systemImage: "list.bullet")
        } description: {
          EmptyView()
        } actions: {
          self.unavailableActions
        }
      }
    }
  }

  // MARK: Functions

  private func qualityLabel(for translation: EpisodeTranslation) -> String {
    var parts: [String] = []
    if translation.isBluRay {
      parts.append("BD")
    }
    parts.append("\(translation.height)p")
    return parts.joined(separator: " • ")
  }

  private func loadTranslations(activeTypes: [EpisodeTranslationType]) async {
    let state: LoadState
    do {
      let translations = try await self.episodeTranslationService.list(
        episodeID: self.episodeID,
        baseURL: self.websiteBaseURLs[self.website],
        activeTypes: activeTypes,
      )
      state = .loaded(translations, activeTypes: activeTypes)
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
