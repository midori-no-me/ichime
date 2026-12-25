import IchimeAnalytics
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowEpisode
import IchimeUtils
import OrderedCollections
import SwiftUI

struct EpisodeListView: View {
  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  #if os(tvOS)
    @Environment(\.dismiss) private var dismiss
  #else
    @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder
  #endif

  // MARK: Properties

  let episodes: [Show.Episode]
  let title: ShowTitle
  let website: Website
  let episodeTranslationService: EpisodeTranslationService

  // MARK: Content Properties

  var body: some View {
    let dateFormat = EpisodeReleaseDateFormatter(.compact, relativeTo: .now)

    List {
      Section("Эпизоды") {
        ForEach(self.episodes) { episode in
          EpisodeDetailButton(
            episodeID: episode.id,
            episodeLabel: episode.label,
            showTitle: self.title,
            website: self.website,
            episodeTranslationService: self.episodeTranslationService,
          ) {
            HStack {
              Text(verbatim: episode.label)

              Spacer()

              if let uploadedAt = episode.uploadedAt {
                Text(uploadedAt, format: dateFormat)
                  .foregroundStyle(.secondary)
                  .tint(.primary)
              }
            }
          }
        }
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.episodeList(website: self.website)))
    }
    #if os(tvOS)
      .listStyle(.grouped)
    #else
      .listStyle(.insetGrouped)
      .navigationTitle(Text(verbatim: self.title.preferredTitle(using: self.preferredTitleLanguageOrder)))
    #endif
    .overlay {
      if self.episodes.isEmpty {
        #if os(tvOS)
          ContentUnavailableView {
            Label("Список эпизодов пуст", systemImage: "list.bullet")
          } description: {
            Text("Похоже, их ещё не загрузили.")
          } actions: {
            Button("Назад") {
              self.dismiss()
            }
          }
        #else
          ContentUnavailableView {
            Label("Список эпизодов пуст", systemImage: "list.bullet")
          } description: {
            Text("Похоже, их ещё не загрузили.")
          }
        #endif
      }
    }
  }
}
