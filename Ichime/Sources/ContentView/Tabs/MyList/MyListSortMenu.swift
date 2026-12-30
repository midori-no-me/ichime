import SwiftUI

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
      withAnimation {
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
}
