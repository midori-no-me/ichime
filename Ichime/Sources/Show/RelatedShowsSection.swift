import IchimeCore
import IchimeShowDetails
import SwiftUI

struct RelatedShowsSection: View {
  // MARK: Properties

  let group: ShowDetails.RelatedShowGroup
  let website: Website
  let service: ShowDetailsService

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
    VStack(alignment: .leading) {
      Section(header: SectionHeader(self.title)) {
        ScrollView(.horizontal) {
          ShowCardHStack(cards: self.group.shows, loadMore: nil) { show in
            ShowPreviewCard(
              show: show,
              website: self.website,
              showDetailsService: self.service,
            )
          }
        }
        .scrollIndicators(.hidden)
        #if os(tvOS)
          .scrollClipDisabled()
        #endif
      }
    }
  }
}
