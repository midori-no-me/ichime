#if os(iOS)
  import IchimeSettings
  import OrderedCollections
  import SwiftUI

  struct TitleLanguageOrderView: View {
    // MARK: Properties

    let repository: PreferredTitleLanguageRepository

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
      .listStyle(.insetGrouped)
      .navigationTitle("Названия тайтлов")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        EditButton()
      }
    }
  }
#endif
