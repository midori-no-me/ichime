import SwiftUI

struct SectionHeader: View {
  // MARK: Nested Types

  #if !os(tvOS)
    struct NavigationLink<Value: Hashable>: View {
      // MARK: Properties

      let title: LocalizedStringKey
      let value: Value

      // MARK: Lifecycle

      init(_ title: LocalizedStringKey, value: Value) {
        self.title = title
        self.value = value
      }

      // MARK: Content Properties

      var body: some View {
        SwiftUI.NavigationLink(value: self.value) {
          SectionHeader(Text(self.title), showsChevron: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
      }
    }
  #endif

  // MARK: Properties

  private let title: Text

  #if !os(tvOS)
    private let showsChevron: Bool
  #endif

  // MARK: Lifecycle

  init(_ title: LocalizedStringKey) {
    self.init(Text(title))
  }

  init(_ title: Text) {
    self.title = title
    #if !os(tvOS)
      self.showsChevron = false
    #endif
  }

  #if !os(tvOS)
    private init(_ title: Text, showsChevron: Bool) {
      self.title = title
      self.showsChevron = showsChevron
    }
  #endif

  // MARK: Content Properties

  var body: some View {
    #if os(tvOS)
      self.title
        .font(.headline)
        .fontWeight(.bold)
        .multilineTextAlignment(.leading)
        .foregroundStyle(.secondary)
        .accessibilityLabel(self.title)
        .accessibilityAddTraits(.isHeader)
    #else
      let chevron = Text(Image(systemName: "chevron.forward"))
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.secondary)

      let label = self.showsChevron ? Text("\(self.title)\u{00A0}\(chevron)") : self.title

      label
        .font(.title3)
        .fontWeight(.semibold)
        .multilineTextAlignment(.leading)
        .accessibilityLabel(self.title)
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
