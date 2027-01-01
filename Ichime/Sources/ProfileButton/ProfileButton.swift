import IchimeAuthSession
import SwiftUI

#if os(tvOS)
  import IchimeAnalytics
  import IchimeSettings
  import UIKit
#endif

struct ProfileButton: View {
  // MARK: Nested Types

  private enum Sheet: String, Identifiable {
    case signIn
    case profile
    case settings

    // MARK: Computed Properties

    var id: Self { self }
  }

  // MARK: SwiftUI Properties

  @Environment(.authSession) private var authSession
  @State private var sheet: Sheet?

  // MARK: Content Properties

  var body: some View {
    let currentUser = self.authSession.currentUser
    let name = currentUser?.name

    Menu {
      Button {
        self.sheet = currentUser == nil ? .signIn : .profile
      } label: {
        if let name, !name.isEmpty {
          Text(verbatim: name)
        }
        else if currentUser == nil {
          Text("Войти")
        }
        else {
          Text("Профиль")
        }
      }

      WebsitePicker()
        .pickerStyle(.inline)

      Button("Настройки") {
        self.sheet = .settings
      }
    } label: {
      if let name, !name.isEmpty {
        InitialsLabel(name: name)
      }
      else {
        Label("Профиль", systemImage: "person.crop.circle.badge.plus")
      }
    }
    .adaptiveSheet(item: self.$sheet) { sheet in
      NavigationStack {
        switch sheet {
        case .signIn:
          SignInSheet()
        case .profile:
          ProfileSheet()
        case .settings:
          SettingsView()
        }
      }
    }
  }
}

#if os(tvOS)
  extension View {
    func homeProfileButton(_ button: ProfileButton) -> some View {
      self.background {
        ProfileTabBarAccessory(button: button)
      }
    }
  }

  private struct ProfileTabBarAccessory: UIViewControllerRepresentable {
    // MARK: Nested Types

    struct StyledButton: View {
      // MARK: Properties

      let button: ProfileButton
      // The hosting controller starts a separate SwiftUI view hierarchy.
      let inheritedEnvironment: EnvironmentValues

      // MARK: Content Properties

      var body: some View {
        self.button
          .environment(self.inheritedEnvironment[AuthSession.self])
          .environment(self.inheritedEnvironment[ShikimoriAuthModel.self])
          .environment(self.inheritedEnvironment[Anime365BaseURLRepository.self])
          .environment(self.inheritedEnvironment[Hentai365BaseURLRepository.self])
          .environment(self.inheritedEnvironment[ShikimoriBaseURLRepository.self])
          .environment(self.inheritedEnvironment[WebsitePreferences.self])
          .environment(self.inheritedEnvironment[PlaybackPlayerRepository.self])
          .environment(self.inheritedEnvironment[ImageQualityPreferenceRepository.self])
          .environment(\.activeWebsite, self.inheritedEnvironment.activeWebsite)
          .environment(\.websiteSelection, self.inheritedEnvironment.websiteSelection)
          .environment(\.websiteBaseURLs, self.inheritedEnvironment.websiteBaseURLs)
          .environment(\.reportAnalyticsEvent, self.inheritedEnvironment.reportAnalyticsEvent)
          .labelStyle(.iconOnly)
          .controlSize(.extraLarge)
          .buttonBorderShape(.circle)
      }
    }

    final class Controller: UIViewController {
      // MARK: Nested Types

      private final class AccessoryView: UIView {
        // MARK: Properties

        var onDetach: (() -> Void)?

        // MARK: Overridden Functions

        override func didMoveToSuperview() {
          super.didMoveToSuperview()
          if self.superview == nil {
            self.onDetach?()
          }
        }
      }

      // MARK: Properties

      let host: UIHostingController<ProfileTabBarAccessory.StyledButton>

      private let accessoryView = AccessoryView()

      // MARK: Lifecycle

      init(button: ProfileTabBarAccessory.StyledButton) {
        self.host = UIHostingController(rootView: button)
        self.host.sizingOptions = .intrinsicContentSize
        super.init(nibName: nil, bundle: nil)

        let buttonView = self.host.view!
        buttonView.backgroundColor = .clear
        buttonView.translatesAutoresizingMaskIntoConstraints = false
        self.accessoryView.translatesAutoresizingMaskIntoConstraints = false
        self.accessoryView.addSubview(buttonView)
        NSLayoutConstraint.activate([
          buttonView.leadingAnchor.constraint(equalTo: self.accessoryView.leadingAnchor),
          buttonView.trailingAnchor.constraint(equalTo: self.accessoryView.trailingAnchor),
          buttonView.topAnchor.constraint(equalTo: self.accessoryView.topAnchor),
          buttonView.bottomAnchor.constraint(equalTo: self.accessoryView.bottomAnchor),
        ])
        self.accessoryView.onDetach = { [weak self] in
          Task { @MainActor in
            self?.restoreAfterTransition()
          }
        }
      }

      @available(*, unavailable)
      required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
      }

      // MARK: Overridden Functions

      override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)

        guard self.host.parent == nil, let tabController = self.tabBarController else { return }

        tabController.addChild(self.host)
        self.placeButton(in: tabController.tabBar.leadingAccessoryView)
        self.host.didMove(toParent: tabController)
      }

      override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.removeButton()
      }

      // MARK: Functions

      func removeButton() {
        guard self.host.parent != nil else { return }

        self.host.willMove(toParent: nil)
        self.accessoryView.removeFromSuperview()
        self.host.removeFromParent()
      }

      private func restoreAfterTransition() {
        // UIKit can clear the accessory view during a transition without removing the hosting controller.
        if self.transitionCoordinator?.animate(
          alongsideTransition: nil,
          completion: { [weak self] _ in
            self?.restoreButton()
          },
        ) != true {
          self.restoreButton()
        }
      }

      private func restoreButton() {
        guard let tabController = self.tabBarController,
          self.host.parent === tabController,
          let selectedTab = tabController.selectedViewController,
          sequence(first: self as UIViewController, next: { $0.parent }).contains(where: { $0 === selectedTab })
        else { return }

        self.placeButton(in: tabController.tabBar.leadingAccessoryView)
      }

      private func placeButton(in accessory: UIView) {
        guard self.accessoryView.superview !== accessory else { return }

        accessory.addSubview(self.accessoryView)
        NSLayoutConstraint.activate([
          self.accessoryView.leadingAnchor.constraint(equalTo: accessory.leadingAnchor),
          self.accessoryView.centerYAnchor.constraint(equalTo: accessory.centerYAnchor),
        ])
      }
    }

    // MARK: Properties

    let button: ProfileButton

    // MARK: Static Functions

    static func dismantleUIViewController(_ controller: Controller, coordinator: ()) {
      controller.removeButton()
    }

    // MARK: Functions

    func makeUIViewController(context: Context) -> Controller {
      Controller(button: StyledButton(button: self.button, inheritedEnvironment: context.environment))
    }

    func updateUIViewController(_ controller: Controller, context: Context) {
      controller.host.rootView = StyledButton(button: self.button, inheritedEnvironment: context.environment)
    }
  }
#endif
