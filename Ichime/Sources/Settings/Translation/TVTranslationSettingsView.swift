#if os(tvOS)
  import IchimeAnalytics
  import IchimeCore
  import IchimeSettings
  import OrderedCollections
  import SwiftUI

  struct TVTranslationSettingsView: View {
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
            self.activeRow(type, activeTypes: activeTypes)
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
                Label(type.title, systemImage: "plus.circle.fill")
              }
              .accessibilityLabel("Вернуть перевод: \(type.title)")
            }
          }
        }
      }
      .onAppear {
        self.reportAnalyticsEvent(.screenView(.settingsEpisodeTranslations(website: self.website)))
      }
      .listStyle(.grouped)
      .navigationTitle("Переводы эпизодов")
    }

    // MARK: Content Methods

    private func activeRow(_ type: EpisodeTranslationType, activeTypes: OrderedSet<EpisodeTranslationType>) -> some View
    {
      HStack {
        Text(verbatim: type.title)

        Spacer()

        Menu {
          Button("Выше", systemImage: "arrow.up") {
            self.move(type, by: -1)
          }
          .disabled(type == activeTypes.first)

          Button("Ниже", systemImage: "arrow.down") {
            self.move(type, by: 1)
          }
          .disabled(type == activeTypes.last)

          Divider()

          Button("Скрыть", systemImage: "minus.circle") {
            self.hide(type)
          }
        } label: {
          Image(systemName: "ellipsis")
        }
      }
    }

    // MARK: Functions

    private func move(_ type: EpisodeTranslationType, by offset: Int) {
      var activeTypes = self.repository.activeTypes
      guard let index = activeTypes.firstIndex(of: type), activeTypes.indices.contains(index + offset) else { return }

      activeTypes.swapAt(index, index + offset)
      withAnimation {
        self.repository.activeTypes = activeTypes
      }
    }

    private func hide(_ type: EpisodeTranslationType) {
      var activeTypes = self.repository.activeTypes
      guard let index = activeTypes.firstIndex(of: type) else { return }

      activeTypes.remove(at: index)
      withAnimation {
        self.repository.activeTypes = activeTypes
      }
    }
  }

  #Preview {
    let previewDefaults = UserDefaults(suiteName: "TVTranslationSettingsPreview")
    let repository = EpisodeTranslationPreferencesRepository(userDefaults: previewDefaults, prefix: "preview_")
    withAnimation {
      repository.activeTypes = OrderedSet(EpisodeTranslationType.allCases.filter { $0 != .other })
    }

    return TVTranslationSettingsView(website: .anime365)
      .environment(repository)
  }
#endif
