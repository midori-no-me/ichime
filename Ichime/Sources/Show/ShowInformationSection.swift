import IchimeSettings
import IchimeShow
import IchimeShowDetails
import IchimeUtils
import SwiftUI

struct ShowInformationSection: View {
  // MARK: Nested Types

  private struct Row {
    let title: LocalizedStringKey
    let value: Text?
  }

  // MARK: SwiftUI Properties

  @Environment(\.preferredTitleLanguage) private var preferredTitleLanguage
  @Environment(\.horizontalSizeClass) private var horizontalSizeClass

  // MARK: Properties

  let show: ShowDetails

  // MARK: Computed Properties

  private var generalRows: [Row] {
    let score = self.show.myAnimeListScore.map { Text(verbatim: ShowScoreFormatter.string(for: $0)) }
    let rating = self.show.rating.map { Text(verbatim: $0.label) }
    let season = self.show.airingSeason.map { Text(verbatim: $0.cardLabel) }
    let year = self.show.year.map { Text(verbatim: String($0)) }

    return [
      Row(title: "Оценка MyAnimeList", value: score),
      Row(title: "Возрастной рейтинг", value: rating),
      Row(title: season == nil && year != nil ? "Год" : "Сезон", value: season ?? year),
      Row(title: "Первоисточник", value: self.show.origin.map { Text(verbatim: $0.label) }),
    ]
  }

  private var episodeRows: [Row] {
    let duration = self.show.episodeDuration.map {
      Text($0, format: .units(allowed: [.hours, .minutes], width: .abbreviated))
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
      Row(title: "Тип", value: self.show.kind.map { Text(verbatim: $0.cardLabel) }),
      Row(title: "Эпизоды", value: episodeCount),
    ]

    guard self.show.isAiring else { return rows }

    if let date = self.show.nextEpisodeAt {
      let release = EpisodeReleaseDateFormatter.string(for: date)
      rows.append(Row(title: "Следующий эпизод", value: Text(verbatim: release)))
    }

    rows.append(Row(title: "Длительность эпизода", value: duration))

    return rows
  }

  private var catalogRows: [Row] {
    let titles = self.show.title.orderedTitles(preferredLanguage: self.preferredTitleLanguage).map { language, title in
      "\(title) (\(language.rawValue))"
    }
    let genres = self.show.genres

    var rows = [
      Row(title: "Жанры", value: genres.isEmpty ? nil : Text(verbatim: genres.joined(separator: ", "))),
      Row(
        title: "Названия",
        value: titles.isEmpty ? nil : Text(verbatim: titles.joined(separator: ", ")),
      ),
    ]

    if let linksText = self.linksText {
      rows.append(Row(title: "Ссылки", value: linksText))
    }

    return rows
  }

  private var linksText: Text? {
    #if os(tvOS)
      return nil
    #else
      guard !self.show.links.isEmpty else { return nil }

      var text = AttributedString()
      for (index, link) in self.show.links.enumerated() {
        if index > 0 {
          text += AttributedString(", ")
        }

        var label = AttributedString(link.title)
        label.link = link.url
        text += label
      }
      return Text(text)
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    let columns = [self.generalRows, self.episodeRows, self.catalogRows]

    VStack(alignment: .leading, spacing: 16) {
      SectionHeader("Информация")

      if self.horizontalSizeClass == .regular {
        let gridColumn = GridItem(.flexible(minimum: 0), spacing: 24, alignment: .topLeading)

        LazyVGrid(columns: Array(repeating: gridColumn, count: 3)) {
          ForEach(columns.indices, id: \.self) { index in
            self.column(rows: columns[index])
          }
        }
      }
      else {
        VStack(alignment: .leading, spacing: 16) {
          ForEach(columns.indices, id: \.self) { index in
            self.column(rows: columns[index])
          }
        }
      }
    }
  }

  // MARK: Content Methods

  private func column(rows: [Row]) -> some View {
    VStack(alignment: .leading, spacing: 16) {
      ForEach(rows.indices, id: \.self) { index in
        let row = rows[index]

        VStack(alignment: .leading, spacing: 4) {
          Text(row.title)
            .font(.caption)

          (row.value ?? Text(verbatim: "???"))
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}
