import AuthenticationServices
import IchimeAuthSession
import IchimeSettings
import SwiftUI

@MainActor
@Observable
final class ShikimoriAuthModel {
  // MARK: Properties

  private(set) var isSigningIn = false

  private let service: ShikimoriAuthService
  private let baseURLRepository: ShikimoriBaseURLRepository

  // MARK: Computed Properties

  var accountName: String? { self.service.account.accountName }
  var canSignIn: Bool { self.service.canSignIn }

  // MARK: Lifecycle

  init(service: ShikimoriAuthService, baseURLRepository: ShikimoriBaseURLRepository) {
    self.service = service
    self.baseURLRepository = baseURLRepository
  }

  // MARK: Functions

  func signIn(using browser: WebAuthenticationSession) async throws {
    guard !self.isSigningIn else { return }

    withAnimation {
      self.isSigningIn = true
    }
    defer {
      withAnimation {
        self.isSigningIn = false
      }
    }

    do {
      try await self.service.signIn(at: self.baseURLRepository.baseURL) { url, scheme in
        try await browser.authenticate(using: url, callback: .customScheme(scheme), additionalHeaderFields: [:])
      }
    }
    catch let error as ASWebAuthenticationSessionError where error.code == .canceledLogin {
      return
    }
    catch is CancellationError {
      return
    }
  }

  func signOut() async throws {
    try await self.service.signOut()
  }
}
