import Foundation
import Keychain

struct AccessTokenKeychainRepository {
  // MARK: Properties

  private let keychain = Keychain(service: "dev.midorinome.ichime.anime365")
  private let account = "access-token"

  // MARK: Functions

  func read() throws -> String? {
    guard let data = try self.keychain.read(account: self.account) else { return nil }
    guard let token = String(data: data, encoding: .utf8), !token.isEmpty else {
      return nil
    }

    return token
  }

  func save(_ token: String) throws {
    try self.keychain.save(Data(token.utf8), account: self.account)
  }

  func delete() throws {
    try self.keychain.delete(account: self.account)
  }
}
