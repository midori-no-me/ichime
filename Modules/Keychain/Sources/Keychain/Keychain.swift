import Foundation
import Security

public struct Keychain: Sendable {
  // MARK: Nested Types

  public struct Failure: Error {
    // periphery:ignore - Preserves the original Security status for diagnostics.
    public let status: OSStatus
  }

  // MARK: Properties

  private let service: String

  // MARK: Lifecycle

  public init(service: String) {
    self.service = service
  }

  // MARK: Static Functions

  private static func check(_ status: OSStatus) throws(Failure) {
    guard status == errSecSuccess else {
      throw Failure(status: status)
    }
  }

  // MARK: Functions

  public func read(account: String) throws(Failure) -> Data? {
    var query = self.query(account: account)
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    query[kSecReturnData as String] = true

    var result: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    if status == errSecItemNotFound {
      return nil
    }

    try Self.check(status)
    guard let data = result as? Data else {
      throw Failure(status: errSecDecode)
    }

    return data
  }

  public func save(_ data: Data, account: String) throws(Failure) {
    let query = self.query(account: account)
    let attributes: [String: Any] = [
      kSecValueData as String: data,
      kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
    ]
    let item = query.merging(attributes) { _, value in value }
    let status = SecItemAdd(item as CFDictionary, nil)
    if status == errSecDuplicateItem {
      try Self.check(SecItemUpdate(query as CFDictionary, attributes as CFDictionary))
    }
    else {
      try Self.check(status)
    }
  }

  public func delete(account: String) throws(Failure) {
    let status = SecItemDelete(self.query(account: account) as CFDictionary)
    if status != errSecItemNotFound {
      try Self.check(status)
    }
  }

  private func query(account: String) -> [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: self.service,
      kSecAttrAccount as String: account,
      kSecUseDataProtectionKeychain as String: true,
    ]
  }
}
