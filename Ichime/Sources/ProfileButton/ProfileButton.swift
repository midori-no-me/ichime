import IchimeAuthSession
import IchimeCore
import IchimeSettings
import SwiftUI

#if os(tvOS)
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

  @State private var sheet: Sheet?

  // MARK: Properties

  let anime365BaseURLRepository: Anime365BaseURLRepository
  let hentai365BaseURLRepository: Hentai365BaseURLRepository
  let shikimoriBaseURLRepository: ShikimoriBaseURLRepository
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository
  let anime365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
  let hentai365EpisodeTranslationRepository: EpisodeTranslationPreferencesRepository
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
    .adaptiveSheet(item: self.$sheet) { sheet in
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
          ProfileSheet(authSession: self.authSession, website: self.selectedWebsite)
        case .settings:
          SettingsView(
            anime365BaseURLRepository: self.anime365BaseURLRepository,
            hentai365BaseURLRepository: self.hentai365BaseURLRepository,
            shikimoriBaseURLRepository: self.shikimoriBaseURLRepository,
            preferredTitleLanguageRepository: self.preferredTitleLanguageRepository,
            anime365EpisodeTranslationRepository: self.anime365EpisodeTranslationRepository,
            hentai365EpisodeTranslationRepository: self.hentai365EpisodeTranslationRepository,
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
    // MARK: Nested Types

    struct StyledButton: View {
      // MARK: Properties

      let button: ProfileButton
      let websiteBaseURLs: WebsiteBaseURLs

      // MARK: Content Properties

      var body: some View {
        self.button
          .environment(\.websiteBaseURLs, self.websiteBaseURLs)
          .labelStyle(.iconOnly)
          .controlSize(.extraLarge)
          .buttonBorderShape(.circle)
      }
    }

    final class Controller: UIViewController {
      // MARK: Properties

      let host: UIHostingController<ProfileTabBarAccessory.StyledButton>

      // MARK: Lifecycle

      init(button: ProfileTabBarAccessory.StyledButton) {
        self.host = UIHostingController(rootView: button)
        self.host.sizingOptions = .intrinsicContentSize
        super.init(nibName: nil, bundle: nil)
      }

      @available(*, unavailable)
      required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
      }

      // MARK: Overridden Functions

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

      // MARK: Functions

      func removeButton() {
        guard self.host.parent != nil else { return }
        self.host.willMove(toParent: nil)
        self.host.view.removeFromSuperview()
        self.host.removeFromParent()
      }
    }

    // MARK: SwiftUI Properties

    @Environment(\.websiteBaseURLs) private var websiteBaseURLs

    // MARK: Properties

    let button: ProfileButton

    // MARK: Static Functions

    static func dismantleUIViewController(_ controller: Controller, coordinator: ()) {
      controller.removeButton()
    }

    // MARK: Functions

    func makeUIViewController(context: Context) -> Controller {
      Controller(button: StyledButton(button: self.button, websiteBaseURLs: self.websiteBaseURLs))
    }

    func updateUIViewController(_ controller: Controller, context: Context) {
      controller.host.rootView = StyledButton(button: self.button, websiteBaseURLs: self.websiteBaseURLs)
    }
  }
#endif
