#if os(tvOS)
  import IchimeCore
  import IchimeLibrary
  import IchimeSettings
  import IchimeUtils
  import OrderedCollections
  import SwiftUI

  struct TVMyListView: View {
    // MARK: SwiftUI Properties

    @Environment(\.preferredTitleLanguageOrder) private var titleLanguages
    @State private var selectedEntry: MyListEntry?

    // MARK: Properties

    private var options = MyListOptions()
    private let metadataIconSpacing: CGFloat = 8

    // MARK: Content Properties

    var body: some View {
      MyListContent(filter: self.options.filter, selectedEntry: self.$selectedEntry) { entries in
        self.list(entries: entries)
      }
    }

    // MARK: Content Methods

    private func list(entries: [MyListEntry]) -> some View {
      let sections = self.options.sort.sections(for: entries, reversed: self.options.reversesSort) { entry in
        entry.title.preferredTitle(using: self.titleLanguages)
      }

      return ScrollView {
        LazyVStack(alignment: .leading, spacing: LayoutSpacing.section) {
          TVToolbar(title: Text("Мой список"), subtitle: self.subtitle(entryCount: entries.count)) {
            MyListFilterMenu(filter: self.options.$filter)
              .buttonStyle(.bordered)

            MyListSortMenu(sort: self.options.$sort, reversesSort: self.options.$reversesSort)
          }

          ForEach(sections.elements, id: \.key) { section, entries in
            VStack(alignment: .leading) {
              if let section {
                SectionHeader(LocalizedStringKey(section.label))
              }

              LazyVStack(spacing: 28) {
                ForEach(entries) { entry in
                  self.row(entry)
                }
              }
            }
            .focusSection()
          }
        }
      }
    }

    private func row(_ entry: MyListEntry) -> some View {
      Button {
        self.selectedEntry = entry
      } label: {
        HStack(alignment: .center, spacing: 28) {
          self.rowDetails(entry)
          self.scoreColumn(entry.score)
        }
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
    }

    private func rowDetails(_ entry: MyListEntry) -> some View {
      ShowTableRow(
        imageURL: entry.posterURL,
        smallImageURL: nil,
        primaryTitle: entry.title.preferredTitle(using: self.titleLanguages),
        secondaryTitle: entry.title.secondaryTitle(using: self.titleLanguages),
      ) {
        MyListStatusLabel(status: entry.status)
          .labelIconToTitleSpacing(self.metadataIconSpacing)

        if let episodes = self.options.sort.episodeCount(for: entry) {
          Text("\(episodes) эп.")
            .foregroundStyle(.secondary)
        }

        if let date = self.options.sort.date(for: entry) {
          Text(date, format: MyListDateFormatter(style: .compact))
            .foregroundStyle(.secondary)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func scoreColumn(_ score: Int?) -> some View {
      Group {
        if let score {
          MyListScoreLabel(score: score, iconSpacing: self.metadataIconSpacing)
        }
        else {
          Text(verbatim: " ")
            .accessibilityHidden(true)
        }
      }
      .font(.caption)
      .frame(width: 200, alignment: .trailing)
    }

    // MARK: Functions

    private func subtitle(entryCount: Int) -> Text {
      Text("\(self.options.filterLabel): \(entryCount) • \(self.options.sort.label)")
    }
  }
#endif
