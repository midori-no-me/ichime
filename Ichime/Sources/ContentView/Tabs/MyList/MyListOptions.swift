import IchimeLibrary
import SwiftUI

struct MyListOptions: DynamicProperty {
  // MARK: SwiftUI Properties

  @AppStorage("myListFilter") var filter: MyListStatus?
  @AppStorage("myListSort") var sort: MyListSort = .title
  @AppStorage("myListSortReversed") var reversesSort = false

  // MARK: Computed Properties

  var filterLabel: String { self.filter?.label ?? String(localized: "Все тайтлы") }
}

struct MyListFilterMenu: View {
  // MARK: SwiftUI Properties

  @Binding var filter: MyListStatus?

  // MARK: Content Properties

  var body: some View {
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
}

struct MyListSortMenu: View {
  // MARK: SwiftUI Properties

  @Binding var sort: MyListSort
  @Binding var reversesSort: Bool

  // MARK: Content Properties

  var body: some View {
    Menu("Сортировка", systemImage: "arrow.up.arrow.down") {
      ForEach(MyListSort.allCases, id: \.self) { sort in
        Toggle(isOn: self.sortSelection(sort)) {
          Text(sort.label)
          if self.sort == sort {
            Text(sort.orderLabel(reversed: self.reversesSort))
          }
        }
      }
    }
  }

  // MARK: Functions

  private func sortSelection(_ sort: MyListSort) -> Binding<Bool> {
    Binding {
      self.sort == sort
    } set: { _ in
      if self.sort == sort {
        self.reversesSort.toggle()
      }
      else {
        self.sort = sort
        self.reversesSort = false
      }
    }
  }
}
