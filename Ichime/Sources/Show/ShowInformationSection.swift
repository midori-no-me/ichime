import IchimeSettings
import IchimeShow
import IchimeShowDetails
import IchimeUtils
import OrderedCollections
import SwiftUI

struct ShowInformationSection: View {
  // MARK: Nested Types

  private struct Row {
    // MARK: Properties

    let title: LocalizedStringKey
    let value: Text?
    let route: AppRoute?

    // MARK: Lifecycle

    init(title: LocalizedStringKey, value: Text?, route: AppRoute? = nil) {
      self.title = title
      self.value = value
      self.route = route
    }
  }

  // MARK: SwiftUI Properties

  @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass

  // MARK: Properties

  #if os(tvOS)
    let rowSpacing: CGFloat = 24
    let titleAndValueSpacing: CGFloat = 8
  #else
    let rowSpacing: CGFloat = 12
    let titleAndValueSpacing: CGFloat = 4
  #endif

  let show: ShowDetails

  // MARK: Computed Properties

  var columnsCount: Int {
    if self.horizontalSizeClass == .regular {
      3
    }
    else {
      1
    }
  }

  private var generalRows: [Row] {
    let score = self.show.myAnimeListScore.map { Text(verbatim: ShowScoreFormatter.string(for: $0)) }
    let rating = self.show.rating.map { Text(verbatim: $0.label) }
    let duration = self.show.episodeDuration.map {
      Text($0, format: .units(allowed: [.hours, .minutes], width: .abbreviated))
    }

    return [
      Row(title: "Оценка MyAnimeList", value: score),
      Row(title: "Возрастной рейтинг", value: rating),
      Row(title: "Первоисточник", value: self.show.origin.map { Text(verbatim: $0.label) }),
      Row(title: "Тип", value: self.show.kind.map { Text(verbatim: $0.cardLabel) }),
      Row(title: "Длительность эпизода", value: duration),
    ]
  }

  private var episodeRows: [Row] {
    let season = self.show.airingSeason
    let year = self.show.year.map { Text(verbatim: String($0)) }
    let premiereDate = self.show.premiereDate.map {
      Text($0, format: PremiereDateFormatter(.long))
    }

    let total = self.show.episodesTotal.map { Text($0, format: .number) } ?? Text(verbatim: "???")
    let episodeCount =
      if self.show.isAiring {
        Text("Вышло \(self.show.episodesReleased ?? 0, format: .number) из \(total) эп.")
      }
      else {
        Text("\(total) эп.")
      }

    var rows = [
      Row(title: "Дата премьеры", value: premiereDate),
      Row(
        title: season == nil && year != nil ? "Год" : "Сезон",
        value: season.map { Text(verbatim: $0.cardLabel) } ?? year,
        route: season.map { .seasonal(.season($0)) },
      ),
      Row(title: "Эпизоды", value: episodeCount),
    ]

    guard self.show.isAiring else { return rows }

    if let date = self.show.nextEpisodeAt {
      let format = EpisodeReleaseDateFormatter(.long, relativeTo: .now)
      rows.append(Row(title: "Следующий эпизод", value: Text(date, format: format)))
    }

    return rows
  }

  private var catalogRows: [Row] {
    let titles = self.show.title.orderedTitles(using: self.preferredTitleLanguageOrder).elements.map {
      language,
      title in
      "\(title) (\(language.titleQualifier))"
    }
    let genres = self.show.genres

    return [
      Row(title: "Жанры", value: genres.isEmpty ? nil : Text(verbatim: genres.joined(separator: ", "))),
      Row(
        title: "Названия",
        value: titles.isEmpty ? nil : Text(verbatim: titles.joined(separator: ", ")),
      ),
    ]
  }

  // MARK: Content Properties

  var body: some View {
    VStack(alignment: .leading) {
      Section(header: SectionHeader("Информация")) {
        self.columns
      }
    }
    #if os(tvOS)
      .focusSection()
    #endif
  }

  @ViewBuilder
  var columns: some View {
    let items = [self.generalRows, self.episodeRows, self.catalogRows]

    let gridColumn = GridItem(.flexible(minimum: 0), spacing: self.rowSpacing, alignment: .topLeading)

    LazyVGrid(columns: Array(repeating: gridColumn, count: self.columnsCount), spacing: self.rowSpacing) {
      ForEach(items.indices, id: \.self) { index in
        self.column(rows: items[index])
      }
    }
  }

  // MARK: Content Methods

  private func column(rows: [Row]) -> some View {
    VStack(alignment: .leading, spacing: self.rowSpacing) {
      ForEach(rows.indices, id: \.self) { index in
        let row = rows[index]

        if let route = row.route {
          NavigationLink(value: route) {
            self.rowLabel(row)
              .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
        }
        else {
          self.rowLabel(row)
        }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func rowLabel(_ row: Row) -> some View {
    VStack(alignment: .leading, spacing: self.titleAndValueSpacing) {
      HStack(spacing: 4) {
        Text(row.title)
          .font(.caption)

        #if os(iOS)
          if row.route != nil {
            Image(systemName: "chevron.forward")
              .font(.caption2.weight(.semibold))
              .foregroundStyle(.secondary)
              .accessibilityHidden(true)
          }
        #endif
      }

      (row.value ?? Text(verbatim: "???"))
        .font(.caption)
        .foregroundStyle(.secondary)
    }
    .accessibilityElement(children: .combine)
  }
}
