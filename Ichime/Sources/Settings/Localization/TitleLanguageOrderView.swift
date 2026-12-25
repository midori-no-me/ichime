#if os(iOS)
  import IchimeAnalytics
  import IchimeCore
  import IchimeSettings
  import OrderedCollections
  import SwiftUI

  struct TitleLanguageOrderView: View {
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
            Text(verbatim: language.title)
          }
          .onMove { offsets, destination in
            var updatedOrder = order
            updatedOrder.move(indices: offsets, to: destination)
            withAnimation {
              self.repository.order = updatedOrder
            }
          }
        }
      }
      .onAppear {
        self.reportAnalyticsEvent(.screenView(.settingsTitleLanguageOrder(website: self.activeWebsite)))
      }
      .listStyle(.insetGrouped)
      .navigationTitle("Названия тайтлов")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        EditButton()
      }
    }
  }
#endif
