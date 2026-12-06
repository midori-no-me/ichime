/// Returns the uppercase initials of the first two whitespace-separated name parts.
public func initials(from fullName: String) -> String {
  let words = fullName.split(whereSeparator: \.isWhitespace)
  return String(words.prefix(2).compactMap(\.first)).uppercased()
}
