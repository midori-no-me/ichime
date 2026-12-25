#if os(iOS)
  import IchimeAnalytics
  import IchimeCore
  import IchimeSettings
  import OrderedCollections
  import SwiftUI

  struct TitleLanguageOrderView: View {
    // MARK: SwiftUI Properties

    @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
    @Environment(PreferredTitleLanguageRepository.self) private var repository

    // MARK: Properties

    let website: Website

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
        self.reportAnalyticsEvent(.screenView(.settingsTitleLanguageOrder(website: self.website)))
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
