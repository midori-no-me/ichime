import IchimeCore
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import SwiftUI

struct RelatedShowsSection: View {
  // MARK: Properties

  let group: ShowDetails.RelatedShowGroup
  let result: Result<[Int: ShowDetails.RelatedShowPreview], any Error>?
  let website: Website
  let service: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService
  let retry: () -> Void

  // MARK: Computed Properties

  private var title: LocalizedStringKey {
    switch self.group.relationKind {
    case .adaptation: "Адаптации"
    case .alternativeSetting: "Альтернативные сеттинги"
    case .alternativeVersion: "Альтернативные версии"
    case .character: "Общие персонажи"
    case .fullStory: "Полные истории"
    case .other: "Прочие связи"
    case .parentStory: "Основные истории"
    case .prequel: "Приквелы"
    case .sequel: "Сиквелы"
    case .sideStory: "Побочные истории"
    case .spinOff: "Спин-оффы"
    case .summary: "Краткие пересказы"
    case .unrecognized(let value): LocalizedStringKey(value.replacingOccurrences(of: "_", with: " ").capitalized)
    }
  }

  // MARK: Content Properties

  var body: some View {
    PaginatedShowCardSection(
      title: self.title,
      emptyDescription: "Тайтлы не найдены в каталоге.",
      result: self.result?.map { previews in
        self.group.myAnimeListIDs.compactMap { previews[$0] }
      },
      placeholderCount: self.group.myAnimeListIDs.count,
      retry: self.retry,
    ) { show in
      ShowPreviewCard(
        show: show,
        website: self.website,
        showDetailsService: self.service,
        episodeTranslationService: self.episodeTranslationService,
        catalogService: self.catalogService,
      )
    }
  }
}
