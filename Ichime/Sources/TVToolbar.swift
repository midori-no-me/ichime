#if os(tvOS)
  import SwiftUI

  struct TVToolbar<Buttons: View>: View {
    // MARK: Properties

    private let title: Text?
    private let subtitle: Text?
    private let buttons: Buttons

    // MARK: Lifecycle

    init(title: Text, subtitle: Text? = nil, @ViewBuilder buttons: () -> Buttons = { EmptyView() }) {
      self.title = title
      self.subtitle = subtitle
      self.buttons = buttons()
    }

    init(@ViewBuilder buttons: () -> Buttons = { EmptyView() }) {
      self.title = nil
      self.subtitle = nil
      self.buttons = buttons()
    }

    // MARK: Content Properties

    var body: some View {
      HStack(alignment: .center, spacing: 24) {
        if let title = self.title {
          VStack(alignment: .leading) {
            title
              .font(.subheadline)
              .fontWeight(.semibold)

            (self.subtitle ?? Text(verbatim: " "))
              .font(.caption)
              .foregroundStyle(.secondary)
              .accessibilityHidden(self.subtitle == nil)
          }
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        else {
          Spacer(minLength: 0)
        }

        self.buttons
      }
      .focusSection()
    }
  }
#endif
