import Foundation
import Security

enum AccessTokenKeychain {
  // MARK: Nested Types

  private struct KeychainError: Error {
    let status: OSStatus
  }

  // MARK: Static Computed Properties

  private static var query: [String: Any] {
    [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: "dev.midorinome.ichime.anime365",
      kSecAttrAccount as String: "access-token",
    ]
  }

  // MARK: Static Functions

  static func read() throws -> String? {
    var query = Self.query
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    query[kSecReturnData as String] = true

    var result: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    if status == errSecItemNotFound {
      return nil
    }

    try Self.check(status)
    guard let data = result as? Data, let token = String(data: data, encoding: .utf8), !token.isEmpty else {
      throw KeychainError(status: errSecDecode)
    }
    return token
  }

  static func save(_ token: String) throws {
    let attributes: [String: Any] = [
      kSecValueData as String: Data(token.utf8),
      kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
    ]
    let status = SecItemAdd(Self.query.merging(attributes) { _, value in value } as CFDictionary, nil)
    if status == errSecDuplicateItem {
      try Self.check(SecItemUpdate(Self.query as CFDictionary, attributes as CFDictionary))
    }
    else {
      try Self.check(status)
    }
  }

  static func delete() throws {
    let status = SecItemDelete(Self.query as CFDictionary)
    if status != errSecItemNotFound {
      try Self.check(status)
    }
  }

  private static func check(_ status: OSStatus) throws {
    guard status == errSecSuccess else {
      throw KeychainError(status: status)
    }
  }
}
