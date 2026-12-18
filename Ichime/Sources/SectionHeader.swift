import SwiftUI

struct SectionHeader: View {
  // MARK: Properties

  let title: LocalizedStringKey

  #if !os(tvOS)
    var showsChevron = false
  #endif

  // MARK: Content Properties

  var body: some View {
    #if os(tvOS)
      Text(self.title)
        .font(.headline)
        .fontWeight(.bold)
        .multilineTextAlignment(.leading)
        .foregroundStyle(.secondary)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isHeader)
    #else
      let chevron = Text(Image(systemName: "chevron.forward"))
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.secondary)

      let title = Text(self.title)
      let label = self.showsChevron ? Text("\(title)\u{00A0}\(chevron)") : title

      label
        .font(.title3)
        .fontWeight(.semibold)
        .multilineTextAlignment(.leading)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isHeader)
    #endif
  }
}

#Preview {
  NavigationStack {
    ScrollView(.vertical) {
      VStack(spacing: 24) {
        VStack(alignment: .leading) {
          Section(header: SectionHeader(title: "Популярное")) {
            ScrollView(.horizontal) {
              HStack {
                ForEach(0..<5) { i in
                  RoundedRectangle(cornerRadius: 12, style: .circular)
                    .fill(.secondary)
                    .frame(width: 100, height: 100)
                }
              }
            }
            .scrollClipDisabled()
            .scrollIndicators(.hidden)
          }
        }

        VStack(alignment: .leading) {
          Section(header: SectionHeader(title: "Самые популярные аниме за последний месяц")) {
            ScrollView(.horizontal) {
              HStack {
                ForEach(0..<5) { i in
                  RoundedRectangle(cornerRadius: 12, style: .circular)
                    .fill(.secondary)
                    .frame(width: 100, height: 100)
                }
              }
            }
            .scrollClipDisabled()
            .scrollIndicators(.hidden)
          }
        }
      }
      .horizontalSafeAreaPadding()
    }
  }
}
