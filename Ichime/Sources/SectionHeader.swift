import SwiftUI

struct SectionHeader: View {
  // MARK: Nested Types

  #if !os(tvOS)
    struct Link<Destination: View>: View {
      // MARK: Properties

      let title: LocalizedStringKey
      let destination: () -> Destination

      // MARK: Lifecycle

      init(_ title: LocalizedStringKey, @ViewBuilder destination: @escaping () -> Destination) {
        self.title = title
        self.destination = destination
      }

      // MARK: Content Properties

      var body: some View {
        NavigationLink(destination: self.destination) {
          SectionHeader(self.title, showsChevron: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
      }
    }
  #endif

  // MARK: Properties

  let title: LocalizedStringKey

  #if !os(tvOS)
    private let showsChevron: Bool
  #endif

  // MARK: Lifecycle

  init(_ title: LocalizedStringKey) {
    self.title = title
    #if !os(tvOS)
      self.showsChevron = false
    #endif
  }

  #if !os(tvOS)
    private init(_ title: LocalizedStringKey, showsChevron: Bool) {
      self.title = title
      self.showsChevron = showsChevron
    }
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
      VStack(spacing: LayoutSpacing.section) {
        VStack(alignment: .leading) {
          Section(header: SectionHeader("Популярное")) {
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
        #if os(tvOS)
          .focusSection()
        #endif

        VStack(alignment: .leading) {
          Section(header: SectionHeader("Самые популярные аниме за последний месяц")) {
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
        #if os(tvOS)
          .focusSection()
        #endif
      }
      .horizontalSafeAreaPadding()
    }
  }
}
