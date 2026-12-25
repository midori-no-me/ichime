import IchimeAnalytics
import SwiftUI

struct PaginatedShowCardConfiguration<Item: Hashable & Sendable, Cursor, Card: View> {
  let title: LocalizedStringKey
  let emptyDescription: LocalizedStringKey
  let screen: Screen
  let initialCursor: Cursor
  let loadPage: ShowCardPages<Item, Cursor>.LoadPage
  @ViewBuilder let renderCard: (Item) -> Card
}
