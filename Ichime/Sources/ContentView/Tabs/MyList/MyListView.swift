import Anime365Kit
import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import IchimeSettings
import IchimeUtils
import OrderedCollections
import SwiftData
import SwiftUI

struct MyListView: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.myShowList) private var myShowList
  @Environment(\.preferredTitleLanguageOrder) private var titleLanguages
  @Environment(.authSession) private var authSession
  #if os(iOS)
    @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  #endif
  @AppStorage("myListFilter") private var filter: MyListStatus?
  @AppStorage("myListSort") private var sort: MyListSort = .title

  @State private var selectedEntry: MyListEntry?

  // MARK: Properties

  private let layout: ShowCardLayout = .init()

  // MARK: Computed Properties

  private var filterLabel: String { self.filter?.label ?? String(localized: "Все тайтлы") }

  // MARK: Content Properties

  var body: some View {
    Group {
      if self.authSession.currentUser == nil {
        self.list(entries: [])
          .overlay {
            ContentUnavailableView(
              "Войдите в аккаунт",
              systemImage: "person.crop.circle",
              description: Text("После входа здесь появится ваш список Anime 365."),
            )
            #if os(tvOS)
              .focusable()
            #endif
          }
      }
      else {
        switch self.myShowList.modelContainerResult {
        case .success(let container):
          MyListQuery(status: self.filter) { result in
            switch result {
            case .success(let entries):
              self.list(entries: entries)
                .overlay {
                  if entries.isEmpty {
                    ContentUnavailableView("Список пуст", systemImage: "rectangle.stack")
                      #if os(tvOS)
                        .focusable()
                      #else
                        .allowsHitTesting(false)
                      #endif
                  }
                }
            case .failure(let error):
              self.list(entries: [])
                .overlay { self.storageError(error) }
            }
          }
          .modelContainer(container)
        case .failure(let error):
          self.list(entries: [])
            .overlay { self.storageError(error) }
        case nil:
          self.list(entries: [])
        }
      }
    }
    .refreshable {
      await self.refresh()
    }
    .adaptiveSheet(item: self.$selectedEntry) { entry in
      MyListEntrySheet(showID: entry.id)
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.myList(website: self.activeWebsite)))
    }
  }

  private var filterMenu: some View {
    Menu("Фильтр", systemImage: "line.3.horizontal.decrease") {
      Picker("Все тайтлы", selection: self.$filter) {
        Text("Все тайтлы").tag(nil as MyListStatus?)
      }

      Divider()

      Picker("Список", selection: self.$filter) {
        ForEach(MyListStatus.allCases, id: \.self) { filter in
          Text(filter.label).tag(Optional(filter))
        }
      }
    }
  }

  private var sortMenu: some View {
    Menu("Сортировка", systemImage: "arrow.up.arrow.down") {
      Picker("Сортировка", selection: self.$sort) {
        ForEach(MyListSort.allCases, id: \.self) { sort in
          Text(sort.label).tag(sort)
        }
      }
    }
  }

  // MARK: Content Methods

  private func list(entries: [MyListEntry]) -> some View {
    let sections = self.sort.sections(for: entries) { entry in
      entry.title.preferredTitle(using: self.titleLanguages)
    }

    return self.scrollableContent(sections)
      #if os(iOS)
        .toolbar {
          ToolbarItemGroup {
            self.filterMenu

            self.sortMenu
          }

          ToolbarSpacer()

          if let user = self.authSession.currentUser {
            ToolbarItemGroup {
              ShareLink(
                item: animeListWebsiteURL(
                  baseURL: self.websiteBaseURLs.anime365,
                  userID: user.id,
                  filter: self.filter?.websiteFilter,
                )
              )
            }
          }
        }
        .navigationTitle("Мой список")
        .navigationSubtitle(self.subtitle(entryCount: entries.count))
      #endif
  }

  @ViewBuilder
  private func scrollableContent(_ sections: OrderedDictionary<MyListSection, [MyListEntry]>) -> some View {
    #if os(tvOS)
      ScrollView {
        LazyVStack(alignment: .leading, spacing: LayoutSpacing.section) {
          TVToolbar(
            title: Text("Мой список"),
            subtitle: self.subtitle(entryCount: sections.values.reduce(0) { $0 + $1.count }),
          ) {
            self.filterMenu
              .buttonStyle(.bordered)

            self.sortMenu
          }

          ForEach(sections.elements, id: \.key) { section, entries in
            VStack(alignment: .leading) {
              Section(header: SectionHeader(LocalizedStringKey(section.label))) {
                LazyVStack(alignment: .leading, spacing: self.layout.spacing) {
                  ForEach(entries) { entry in
                    self.row(entry)
                  }
                }
              }
            }
            .focusSection()
          }
        }
      }
    #else
      List {
        ForEach(sections.elements, id: \.key) { section, entries in
          Section(header: Text(verbatim: section.label)) {
            ForEach(entries) { entry in
              self.row(entry)
            }
          }
          .sectionIndexLabel(section.indexLabel)
        }
      }
      .listStyle(.plain)
      .listSectionIndexVisibility(self.sort == .title || self.sort == .score ? .visible : .hidden)
    #endif
  }

  private func row(_ entry: MyListEntry) -> some View {
    Button {
      self.selectedEntry = entry
    } label: {
      ShowRow(
        imageURL: entry.posterURL,
        topChip: entry.score.map(String.init),
        metadataItems: self.metadataItems(for: entry),
        label: entry.title.preferredTitle(using: self.titleLanguages),
        secondaryLabel: entry.title.secondaryTitle(using: self.titleLanguages),
      )
      .frame(maxWidth: .infinity, alignment: .leading)
      .contentShape(Rectangle())
    }
    #if os(tvOS)
      .buttonStyle(.card)
    #else
      .buttonStyle(.plain)
    #endif
  }

  private func storageError(_ error: any Error) -> some View {
    ErrorContentUnavailableView(error)
      #if os(tvOS)
        .focusable()
      #endif
  }

  // MARK: Functions

  private func metadataItems(for entry: MyListEntry) -> [String] {
    let dateLabel: String? = self.sort.date(for: entry).flatMap { date in
      let formattedDate = date.formatted(MyListDateFormatter())
      return switch self.sort {
      case .title, .score: nil
      case .addedAt: String(localized: "Добавлено \(formattedDate)")
      case .watchedAt: String(localized: "Просмотрено \(formattedDate)")
      case .updatedAt: String(localized: "Обновлено \(formattedDate)")
      }
    }

    return [
      self.filter == nil ? entry.status?.label : nil,
      entry.episodes > 0 ? String(localized: "\(entry.episodes) эп.") : nil,
      dateLabel,
    ].compactMap { $0 }
  }

  private func subtitle(entryCount: Int) -> Text {
    Text("\(self.filterLabel): \(entryCount) • \(self.sort.label)")
  }

  private func refresh() async {
    try? await self.myShowList.sync()
  }
}

private struct MyListEntrySheet: View {
  // MARK: SwiftUI Properties

  @Environment(\.dismiss) private var dismiss

  // MARK: Properties

  let showID: Int

  // MARK: Content Properties

  var body: some View {
    VStack {
      Text("ID тайтла: \(self.showID)")

      Button("Закрыть") {
        self.dismiss()
      }
    }
    .padding()
  }
}

extension MyListStatus {
  fileprivate var label: String {
    switch self {
    case .watching: String(localized: "Смотрю")
    case .completed: String(localized: "Просмотрено")
    case .onHold: String(localized: "Отложено")
    case .dropped: String(localized: "Брошено")
    case .planned: String(localized: "Запланировано")
    }
  }
}
