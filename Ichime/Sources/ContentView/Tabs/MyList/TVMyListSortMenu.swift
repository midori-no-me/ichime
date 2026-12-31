#if os(tvOS)
  import SwiftUI

  struct TVMyListSortMenu: View {
    // MARK: SwiftUI Properties

    @Binding var sort: MyListSort
    @Binding var reversesSort: Bool

    @State private var showsSortOptions = false

    // MARK: Content Properties

    var body: some View {
      Button("Сортировка") {
        self.showsSortOptions = true
      }
      // On tvOS, a SwiftUI Menu fails to open from a toolbar item inside a modal.
      .confirmationDialog("Сортировка", isPresented: self.$showsSortOptions, titleVisibility: .visible) {
        ForEach(MyListSort.allCases, id: \.self) { sort in
          Button(sort.label) {
            withAnimation {
              self.reversesSort = self.sort == sort && !self.reversesSort
              self.sort = sort
            }
          }
        }
      } message: {
        Text("\(self.sort.label) • \(self.sort.orderLabel(reversed: self.reversesSort))")
      }
    }
  }
#endif
