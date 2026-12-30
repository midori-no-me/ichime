/// Builds the unescaped `chips` query value used by the Anime365 catalog.
/// Pass the result to the API client for URL encoding.
public struct SeriesChips: Sendable {
  // MARK: Nested Types

  public struct Field: RawRepresentable, Hashable, Sendable {
    // MARK: Static Properties

    // periphery:ignore - Used by SeriesChipsTests in the standalone package.
    public static let genre: Self = .init(rawValue: "genre")
    public static let type: Self = .init(rawValue: "type")
    public static let studio: Self = .init(rawValue: "studio")
    // periphery:ignore - Used by SeriesChipsTests in the standalone package.
    public static let rating: Self = .init(rawValue: "rating")
    public static let yearSeason: Self = .init(rawValue: "yearseason")
    // periphery:ignore - Used by SeriesChipsTests in the standalone package.
    public static let isAiring: Self = .init(rawValue: "isAiring")
    // periphery:ignore - Used by SeriesChipsTests in the standalone package.
    public static let isActive: Self = .init(rawValue: "isActive")
    /// The website sends `and` or `or` here when it selects multiple genres.
    // periphery:ignore - Used by SeriesChipsTests in the standalone package.
    public static let genreOperator: Self = .init(rawValue: "genre_op")

    // MARK: Properties

    public let rawValue: String

    // MARK: Lifecycle

    public init(rawValue: String) {
      self.rawValue = rawValue
    }
  }

  public enum Match: String, CaseIterable, Sendable {
    case exclude = "!="
    case any = "="
    case all = "@="
  }

  public enum Value: ExpressibleByStringLiteral, Sendable {
    /// An exact value or a catalog preset such as `top100` or `decade_1990`.
    case token(String)
    case flag(Bool)
    case range(from: String, through: String)
    case atLeast(String)
    case atMost(String)

    // MARK: Lifecycle

    public init(stringLiteral value: String) {
      self = .token(value)
    }

    public init(_ value: some LosslessStringConvertible) {
      self = .token(String(value))
    }

    // MARK: Static Functions

    private static func encodeToken(_ token: String) throws -> String {
      guard !token.isEmpty, !token.contains(where: { ",;=".contains($0) }) else {
        throw BuildError.invalidValue(token)
      }

      return token
    }

    // MARK: Functions

    fileprivate func encoded() throws -> String {
      switch self {
      case .token(let token): try Self.encodeToken(token)
      case .flag(let enabled): enabled ? "1" : "0"
      case .range(let start, let end): try "\(Self.encodeToken(start))-\(Self.encodeToken(end))"
      case .atLeast(let start): try "\(Self.encodeToken(start))-"
      case .atMost(let end): try "-\(Self.encodeToken(end))"
      }
    }
  }

  public enum BuildError: Error, Equatable {
    case invalidField(String)
    case invalidValue(String)
  }

  private struct Group: Sendable {
    let field: Field
    var valuesByMatch: [Match: [Value]] = [:]
  }

  // MARK: Properties

  private var groups: [Group] = []

  // MARK: Lifecycle

  public init() {}

  // MARK: Functions

  public mutating func add(_ field: Field, _ value: Value, matching match: Match = .any) {
    self.add(field, values: [value], matching: match)
  }

  /// Appends values to the same field and operator, where they form a comma-separated list.
  public mutating func add(_ field: Field, values: [Value], matching match: Match = .any) {
    guard !values.isEmpty else { return }

    let index = self.groups.firstIndex { $0.field == field } ?? self.groups.endIndex
    if index == self.groups.endIndex {
      self.groups.append(Group(field: field))
    }
    self.groups[index].valuesByMatch[match, default: []].append(contentsOf: values)
  }

  /// Returns nil for an empty selection. Throws when a token contains a chips delimiter.
  public func build() throws -> String? {
    guard !self.groups.isEmpty else { return nil }

    var clauses: [String] = []
    for group in self.groups {
      let field = group.field.rawValue
      guard !field.isEmpty, !field.contains(where: { $0.isWhitespace || ",;=!@".contains($0) }) else {
        throw BuildError.invalidField(field)
      }

      for match in Match.allCases {
        guard let values = group.valuesByMatch[match] else { continue }

        var seen: Set<String> = []
        let encodedValues = try values.map { try $0.encoded() }.filter { seen.insert($0).inserted }
        clauses.append(field + match.rawValue + encodedValues.joined(separator: ","))
      }
    }
    return clauses.joined(separator: ";")
  }
}
