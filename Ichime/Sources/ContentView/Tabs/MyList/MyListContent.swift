import IchimeAnalytics
import IchimeAuthSession
import IchimeCore
import IchimeLibrary
import SwiftUI

struct MyListContent<Content: View>: View {
  // MARK: SwiftUI Properties

  @Environment(.activeWebsite) private var activeWebsite
  @Environment(.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.myShowList) private var myShowList
  @Environment(.authSession) private var authSession

  // MARK: Properties

  let filter: MyListStatus?
  @Binding var selectedEntry: MyListEntry?

  @ViewBuilder let content: ([MyListEntry]) -> Content

  // MARK: Content Properties

  var body: some View {
    Group {
      if self.authSession.currentUser == nil {
        self.content([])
          .overlay {
            self.statusOverlay {
              ContentUnavailableView(
                "Войдите в аккаунт",
                systemImage: "person.crop.circle",
                description: Text("После входа здесь появится ваш список Anime 365."),
              )
            }
          }
      }
      else if let error = self.myShowList.storageError {
        self.content([])
          .overlay { self.storageError(error) }
      }
      else if !self.myShowList.isStorageReady {
        self.content([])
          .overlay { self.statusOverlay { ProgressView() } }
      }
      else {
        MyListQuery(status: self.filter) { result in
          switch result {
          case .success(let entries):
            self.content(entries)
              .overlay {
                if entries.isEmpty {
                  self.statusOverlay(allowsHitTesting: false) {
                    ContentUnavailableView("Список пуст", systemImage: "rectangle.stack")
                  }
                }
              }
          case .failure(let error):
            self.content([])
              .overlay { self.storageError(error) }
          }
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

  // MARK: Content Methods

  private func statusOverlay(
    allowsHitTesting: Bool = true,
    @ViewBuilder content: () -> some View,
  ) -> some View {
    #if os(tvOS)
      content()
        .focusable()
    #else
      content()
        .allowsHitTesting(allowsHitTesting)
    #endif
  }

  private func storageError(_ error: any Error) -> some View {
    self.statusOverlay {
      ErrorContentUnavailableView(error)
    }
  }

  // MARK: Functions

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
