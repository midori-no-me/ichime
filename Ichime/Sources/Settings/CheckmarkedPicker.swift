import SwiftUI

#if os(tvOS)
  /// A drop-in replacement for SwiftUI's `Picker` that marks the selected option in inline and navigation-link pickers.
  /// Keep each supported initializer's signature compatible with its native counterpart.
  struct CheckmarkedPicker<Label: View, SelectionValue: Hashable, Content: View>: View {
    // MARK: Properties

    private let picker: Picker<Label, SelectionValue, CheckmarkedPickerOptions<SelectionValue, Content>>

    // MARK: Lifecycle

    init(
      selection: Binding<SelectionValue>,
      @ViewBuilder content: () -> Content,
      @ViewBuilder label: () -> Label,
    ) {
      self.picker = Picker(selection: selection) {
        CheckmarkedPickerOptions(content: content(), selection: selection)
      } label: {
        label()
      }
    }

    // MARK: Content Properties

    var body: some View { self.picker }
  }

  extension CheckmarkedPicker where Label == Text {
    init(
      _ titleKey: LocalizedStringKey,
      selection: Binding<SelectionValue>,
      @ViewBuilder content: () -> Content,
    ) {
      self.init(selection: selection, content: content) {
        Text(titleKey)
      }
    }

    init(
      _ titleKey: LocalizedStringKey,
      selection: Binding<SelectionValue>,
      @ViewBuilder content: () -> Content,
      @ViewBuilder currentValueLabel: () -> some View,
    ) {
      self.picker = Picker(titleKey, selection: selection) {
        CheckmarkedPickerOptions(content: content(), selection: selection)
      } currentValueLabel: {
        currentValueLabel()
      }
    }
  }

  private struct CheckmarkedPickerOptions<SelectionValue: Hashable, Content: View>: View {
    // MARK: Properties

    let content: Content
    let selection: Binding<SelectionValue>

    // MARK: Content Properties

    var body: some View {
      ForEach(subviews: self.content) { option in
        if let tag = option.containerValues.tag(for: SelectionValue.self) {
          // Inline and navigation-link pickers omit the checkmark on tvOS.
          HStack {
            option

            Spacer()

            Image(systemName: "checkmark")
              .accessibilityHidden(true)
              .opacity(self.selection.wrappedValue == tag ? 1 : 0)
          }
          .tag(tag)
        }
        else {
          option
        }
      }
    }
  }
#else
  typealias CheckmarkedPicker<Label: View, SelectionValue: Hashable, Content: View> = Picker<
    Label, SelectionValue, Content
  >
#endif
