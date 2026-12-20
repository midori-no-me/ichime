import SwiftUI

struct ShowScreenshotGallery: View {
  // MARK: Nested Types

  struct Presentation: Identifiable {
    let id = UUID()
    let screenshots: [URL]
    let selectedIndex: Int
  }

  // MARK: SwiftUI Properties

  @Environment(\.dismiss) private var dismiss
  @State private var selectedIndex: Int
  #if os(iOS)
    @State private var showsControls = true
  #endif

  // MARK: Properties

  let screenshots: [URL]

  // MARK: Computed Properties

  private var subtitle: Text {
    Text("\(self.selectedIndex + 1) из \(self.screenshots.count)")
  }

  // MARK: Lifecycle

  init(screenshots: [URL], selectedIndex: Int) {
    self.screenshots = screenshots
    self._selectedIndex = State(initialValue: selectedIndex)
  }

  // MARK: Content Properties

  var body: some View {
    NavigationStack {
      #if os(tvOS)
        self.tvPager
      #else
        self.fullWidthPager
          .navigationTitle("Скриншот")
          .navigationSubtitle(self.subtitle)
          .navigationBarTitleDisplayMode(.inline)
          .toolbar {
            ToolbarItem(placement: .cancellationAction) {
              Button(role: .close) {
                self.dismiss()
              }
            }
          }
          .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
          .toolbarVisibility(self.showsControls ? .visible : .hidden, for: .navigationBar)
      #endif
    }
    .environment(\.colorScheme, .dark)
    #if os(tvOS)
      .presentationBackground(.black)
    #else
      .statusBarHidden(!self.showsControls)
    #endif
  }

  #if os(tvOS)
    private var tvPager: some View {
      TabView(selection: self.$selectedIndex) {
        ForEach(self.screenshots.indices, id: \.self) { index in
          self.page(for: self.screenshots[index])
            .focusable()
            .frame(
              maxWidth: .infinity,
              maxHeight: .infinity
            )
            .ignoresSafeArea()
            .tag(index)
        }
      }
      // For some reason the page indicator is glued to the bottom of the screen, seems like tvOS bug
      .tabViewStyle(.page)
    }
  #endif

  #if os(iOS)
    private var fullWidthPager: some View {
      ScrollView(.horizontal) {
        LazyHStack(spacing: 0) {
          ForEach(self.screenshots.indices, id: \.self) { index in
            self.page(for: self.screenshots[index])
              .containerRelativeFrame([.horizontal, .vertical])
              .contentShape(Rectangle())
              .onTapGesture(perform: self.toggleControls)
              .accessibilityElement(children: .ignore)
              .accessibilityLabel(
                self.showsControls ? Text("Скрыть панели галереи") : Text("Показать панели галереи")
              )
              .accessibilityAddTraits(.isButton)
              .accessibilityAction(.default, self.toggleControls)
          }
        }
        .scrollTargetLayout()
      }
      .scrollTargetBehavior(.paging)
      .scrollIndicators(.hidden)
      .scrollPosition(
        id: Binding(
          get: { self.selectedIndex },
          set: { index in
            if let index {
              self.selectedIndex = index
            }
          },
        ),
      )
      .ignoresSafeArea(.container)
    }

    private func toggleControls() {
      withAnimation {
        self.showsControls.toggle()
      }
    }
  #endif

  // MARK: Content Methods

  private func page(for url: URL) -> some View {
    AsyncImage(url: url, transaction: .init(animation: .default)) { phase in
      if let image = phase.image {
        image.resizable()
          .scaledToFit()
      }
      else if phase.error != nil {
        Image(systemName: "photo.trianglebadge.exclamationmark")
          .font(.largeTitle)
          .foregroundStyle(.secondary)
      }
      else if phase.image == nil {
        ProgressView()
      }
      else {
        EmptyView()
      }
    }
  }
}
