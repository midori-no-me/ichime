#if os(tvOS)
  import IchimeAnalytics
  import IchimeCore
  import IchimeSettings
  import OrderedCollections
  import SwiftUI

  struct TVTitleLanguageOrderView: View {
    // MARK: SwiftUI Properties

    @Environment(.activeWebsite) private var activeWebsite
    @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
    @Environment(.preferredTitleLanguageRepository) private var repository

    // MARK: Content Properties

    var body: some View {
      let order = self.repository.order

      List {
        Section("Приоритет") {
          ForEach(order) { language in
            self.languageRow(language, order: order)
          }
        }
      }
      .onAppear {
        self.reportAnalyticsEvent(.screenView(.settingsTitleLanguageOrder(website: self.activeWebsite)))
      }
      .listStyle(.grouped)
      .navigationTitle("Названия тайтлов")
    }

    // MARK: Content Methods

    private func languageRow(_ language: PreferredTitleLanguage, order: OrderedSet<PreferredTitleLanguage>) -> some View
    {
      HStack {
        Text(verbatim: language.title)

        Spacer()

        Menu {
          Button("Выше", systemImage: "arrow.up") {
            self.move(language, by: -1)
          }
          .disabled(language == order.first)

          Button("Ниже", systemImage: "arrow.down") {
            self.move(language, by: 1)
          }
          .disabled(language == order.last)
        } label: {
          Image(systemName: "ellipsis")
        }
        .accessibilityLabel(Text(verbatim: language.title))
      }
    }

    // MARK: Functions

    private func move(_ language: PreferredTitleLanguage, by offset: Int) {
      var order = self.repository.order
      guard let index = order.firstIndex(of: language), order.indices.contains(index + offset) else { return }

      order.swapAt(index, index + offset)
      withAnimation {
        self.repository.order = order
      }
    }
  }
#endif
