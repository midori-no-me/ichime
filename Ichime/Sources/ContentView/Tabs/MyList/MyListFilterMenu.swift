import IchimeLibrary
import SwiftUI

struct MyListFilterMenu: View {
  // MARK: SwiftUI Properties

  @Binding var filter: MyListStatus?

  // MARK: Content Properties

  var body: some View {
    let selection = Binding {
      self.filter
    } set: { filter in
      withAnimation {
        self.filter = filter
      }
    }

    Menu("Фильтр", systemImage: "line.3.horizontal.decrease") {
      Picker("Все тайтлы", selection: selection) {
        Text("Все тайтлы").tag(nil as MyListStatus?)
      }

      Divider()

      Picker("Список", selection: selection) {
        ForEach(MyListStatus.allCases, id: \.self) { filter in
          Text(filter.label).tag(Optional(filter))
        }
      }
    }
  }
}
