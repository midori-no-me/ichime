import IchimeAuthSession
import IchimeCore
import IchimeSettings
#if os(tvOS)
  import UIKit
#endif
import SwiftUI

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

  @State private var sheet: Sheet?

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let authSession: AuthSession

  @Binding var selectedWebsite: Website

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

      WebsitePicker(selectedWebsite: self.$selectedWebsite)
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
    .sheet(item: self.$sheet) { sheet in
      NavigationStack {
        switch sheet {
        case .signIn:
          SignInSheet(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            authSession: self.authSession,
            website: self.selectedWebsite,
          )
        case .profile:
          ProfileSheet(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            authSession: self.authSession,
            website: self.selectedWebsite,
          )
        case .settings:
          SettingsView(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
            preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
          )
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
    let button: ProfileButton

    func makeUIViewController(context: Context) -> Controller {
      Controller(button: StyledButton(button: self.button))
    }

    func updateUIViewController(_ controller: Controller, context: Context) {
      controller.host.rootView = StyledButton(button: self.button)
    }

    static func dismantleUIViewController(_ controller: Controller, coordinator: ()) {
      controller.removeButton()
    }

    struct StyledButton: View {
      let button: ProfileButton

      var body: some View {
        self.button
          .labelStyle(.iconOnly)
          .controlSize(.extraLarge)
          .buttonBorderShape(.circle)
      }
    }

    final class Controller: UIViewController {
      let host: UIHostingController<ProfileTabBarAccessory.StyledButton>

      init(button: ProfileTabBarAccessory.StyledButton) {
        self.host = UIHostingController(rootView: button)
        self.host.sizingOptions = .intrinsicContentSize
        super.init(nibName: nil, bundle: nil)
      }

      @available(*, unavailable)
      required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
      }

      override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)

        guard self.host.parent == nil, let tabController = self.tabBarController else { return }
        let accessory = tabController.tabBar.leadingAccessoryView
        let buttonView = self.host.view!
        buttonView.backgroundColor = .clear
        buttonView.translatesAutoresizingMaskIntoConstraints = false

        tabController.addChild(self.host)
        accessory.addSubview(buttonView)
        NSLayoutConstraint.activate([
          buttonView.leadingAnchor.constraint(equalTo: accessory.leadingAnchor),
          buttonView.centerYAnchor.constraint(equalTo: accessory.centerYAnchor),
        ])
        self.host.didMove(toParent: tabController)
      }

      override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.removeButton()
      }

      func removeButton() {
        guard self.host.parent != nil else { return }
        self.host.willMove(toParent: nil)
        self.host.view.removeFromSuperview()
        self.host.removeFromParent()
      }
    }
  }
#endif
