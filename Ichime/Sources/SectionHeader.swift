import SwiftUI

struct SectionHeader: View {
  let title: LocalizedStringKey
  var showsChevron = true

  var body: some View {
    let chevron = Text(Image(systemName: "chevron.forward"))
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(.secondary)

    let title = Text(self.title)
    let label = self.showsChevron ? Text("\(title)\u{00A0}\(chevron)") : title

    label
      .font(.title3.weight(.semibold))
      .multilineTextAlignment(.leading)
      .frame(maxWidth: .infinity, alignment: .leading)
      .accessibilityLabel(title)
      .accessibilityAddTraits(.isHeader)
  }
}

#Preview {
  NavigationStack {
    ScrollView(.vertical) {
      VStack(spacing: 24) {
        VStack {
          SectionHeader(title: "Популярное")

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

        VStack {
          SectionHeader(title: "Самые популярные аниме за последний месяц")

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
      .padding()
    }
  }
}
