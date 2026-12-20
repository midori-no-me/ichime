#if os(iOS)
  import SwiftUI

  struct ExternalLinksSection: View {
    // MARK: Nested Types

    struct Item {
      let title: String
      let url: URL
    }

    // MARK: Properties

    let links: [Item]

    private let spacing: CGFloat = 12

    // MARK: Content Properties

    var body: some View {
      let column = GridItem(.adaptive(minimum: 200), spacing: self.spacing)

      VStack(alignment: .leading, spacing: self.spacing) {
        SectionHeader("Ссылки")

        LazyVGrid(columns: [column], alignment: .leading, spacing: self.spacing) {
          ForEach(self.links.indices, id: \.self) { index in
            self.tile(for: self.links[index])
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Content Methods

    private func tile(for link: Item) -> some View {
      Link(destination: link.url) {
        HStack(spacing: 12) {
          Text(verbatim: link.title)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)

          Image(systemName: "arrow.up.forward")
            .font(.subheadline.weight(.semibold))
            .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 18)
        .background(.quaternary, in: .rect(cornerRadius: 14))
      }
      .buttonStyle(.plain)
    }
  }
#endif
