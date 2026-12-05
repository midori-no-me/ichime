import CryptoKit
import Foundation
import Observation

@Observable @MainActor final class AuthSession {
  // MARK: Nested Types

  enum State: Equatable {
    case restoring
    case unavailable
    case signedOut
    case signedIn(UUID)
  }

  typealias PublishAuthChange = @MainActor (_ update: @MainActor () -> Void) -> Void

  private struct ProfileRefresh {
    let id: UUID
    let baseURL: URL
    let task: Task<Void, Error>
  }

  private struct Credential {
    // MARK: Properties

    let id = UUID()
    let token: String
    let digest: String

    // MARK: Lifecycle

    init(token: String) {
      self.token = token
      self.digest = Data(SHA256.hash(data: Data(token.utf8))).base64EncodedString()
    }
  }

  // MARK: Properties

  private(set) var state: State = .restoring
  private(set) var isSigningIn = false

  private let accessTokenKeychainRepository = AccessTokenKeychainRepository()
  private let cache = CurrentUserCache()
  private let api = Anime365AuthAPI()
  private let publishAuthChange: PublishAuthChange
  @ObservationIgnored private var profileRefresh: ProfileRefresh?
  private var credential: Credential?

  // MARK: Computed Properties

  var currentUser: CurrentUser? {
    guard let credential = self.credential, let entry = self.cache.entry, entry.tokenDigest == credential.digest else {
      return nil
    }

    return entry.user
  }

  // MARK: Lifecycle

  init(publishAuthChange: @escaping PublishAuthChange = { update in update() }) {
    self.publishAuthChange = publishAuthChange
  }

  // MARK: Functions

  func restore() {
    guard self.state == .restoring || self.state == .unavailable else {
      return
    }

    do {
      if let token = try self.accessTokenKeychainRepository.read() {
        let credential = Credential(token: token)

        self.credential = credential
        self.state = .signedIn(credential.id)
      }
      else {
        self.cache.entry = nil
        self.state = .signedOut
      }
    }
    catch {
      self.state = .unavailable
    }
  }

  func signIn(email: String, password: String, baseURL: URL) async throws {
    guard self.state == .signedOut, !self.isSigningIn else {
      return
    }

    self.publishAuthChange {
      self.isSigningIn = true
    }

    defer {
      self.publishAuthChange {
        self.isSigningIn = false
      }
    }

    let token = try await self.api.issueAccessToken(email: email, password: password, baseURL: baseURL)

    try Task.checkCancellation()

    try self.accessTokenKeychainRepository.save(token)

    let credential = Credential(token: token)

    self.publishAuthChange {
      self.cache.entry = nil
      self.credential = credential
      self.state = .signedIn(credential.id)
    }
  }

  func refresh(baseURL: URL) async throws {
    try Task.checkCancellation()
    guard let credential = self.credential else {
      return
    }

    if let refresh = self.profileRefresh, refresh.baseURL == baseURL {
      try await refresh.task.value

      return
    }

    self.profileRefresh?.task.cancel()

    let refreshID = UUID()
    let refreshTask = Task {
      defer {
        if self.profileRefresh?.id == refreshID {
          self.profileRefresh = nil
        }
      }

      let user = try await self.api.getCurrentUser(accessToken: credential.token, baseURL: baseURL)

      try Task.checkCancellation()

      guard self.credential?.id == credential.id else {
        return
      }

      if let user {
        let entry = CurrentUserCache.Entry(tokenDigest: credential.digest, user: user)

        if self.currentUser == nil {
          self.publishAuthChange {
            self.cache.entry = entry
          }
        }
        else {
          self.cache.entry = entry
        }
      }
      else {
        do {
          try self.signOut()
        }
        catch {
          self.publishAuthChange {
            self.cache.entry = nil
          }
          throw error
        }
      }
    }

    self.profileRefresh = ProfileRefresh(id: refreshID, baseURL: baseURL, task: refreshTask)

    try await refreshTask.value
  }

  func signOut() throws {
    try self.accessTokenKeychainRepository.delete()

    self.profileRefresh?.task.cancel()
    self.profileRefresh = nil

    self.publishAuthChange {
      self.credential = nil
      self.cache.entry = nil
      self.state = .signedOut
    }
  }
}
