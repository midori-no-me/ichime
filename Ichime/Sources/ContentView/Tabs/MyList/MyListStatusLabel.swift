import IchimeLibrary
import SwiftUI

struct MyListStatusLabel: View {
  // MARK: Properties

  let status: MyListStatus?

  // MARK: Content Properties

  var body: some View {
    Label {
      Text(self.status?.label ?? String(localized: "Список неизвестен"))
        .foregroundStyle(.secondary)
    } icon: {
      Image(systemName: "circlebadge.fill")
        .foregroundStyle(self.status?.color ?? .secondary)
    }
  }
}

extension MyListStatus {
  var label: String {
    switch self {
    case .watching: String(localized: "Смотрю")
    case .completed: String(localized: "Просмотрено")
    case .onHold: String(localized: "Отложено")
    case .dropped: String(localized: "Брошено")
    case .planned: String(localized: "Запланировано")
    }
  }
}
