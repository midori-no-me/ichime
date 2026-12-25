import IchimeAnalytics
import IchimeCore
import IchimeSettings
import OrderedCollections
import SwiftUI

#if os(iOS)
  struct TranslationSettingsView: View {
    // MARK: SwiftUI Properties

    @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
    @Environment(EpisodeTranslationPreferencesRepository.self) private var repository

    // MARK: Properties

    let website: Website

    // MARK: Content Properties

    var body: some View {
      let activeTypes = self.repository.activeTypes
      let hiddenTypes = EpisodeTranslationType.allCases.filter { !activeTypes.contains($0) }

      List {
        Section("Активные") {
          if activeTypes.isEmpty {
            Text("Вы скрыли все типы переводов.")
              .foregroundStyle(.secondary)
          }

          ForEach(activeTypes) { type in
            Text(verbatim: type.title)
          }
          .onDelete { offsets in
            var updatedTypes = activeTypes
            updatedTypes.subtract(offsets.map { activeTypes[$0] })
            withAnimation {
              self.repository.activeTypes = updatedTypes
            }
          }
          .onMove { offsets, destination in
            var updatedTypes = activeTypes
            updatedTypes.move(indices: offsets, to: destination)
            withAnimation {
              self.repository.activeTypes = updatedTypes
            }
          }
        }

        if !hiddenTypes.isEmpty {
          Section("Скрытые") {
            ForEach(hiddenTypes) { type in
              Button {
                withAnimation {
                  _ = self.repository.activeTypes.append(type)
                }
              } label: {
                Label {
                  Text(verbatim: type.title)
                } icon: {
                  Image(systemName: "plus.circle.fill")
                    .foregroundStyle(.green)
                }
              }
              .accessibilityLabel("Вернуть перевод: \(type.title)")
            }
          }
        }
      }
      .onAppear {
        self.reportAnalyticsEvent(.screenView(.settingsEpisodeTranslations(website: self.website)))
      }
      .listStyle(.insetGrouped)
      .navigationTitle("Переводы эпизодов")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        EditButton()
      }
    }
  }

  #Preview {
    let previewDefaults = UserDefaults(suiteName: "TranslationSettingsPreview")
    let repository = EpisodeTranslationPreferencesRepository(userDefaults: previewDefaults, prefix: "preview_")
    withAnimation {
      repository.activeTypes = OrderedSet(EpisodeTranslationType.allCases.filter { $0 != .other })
    }

    return NavigationStack {
      TranslationSettingsView(website: .anime365)
        .environment(repository)
    }
  }
#endif
