import Foundation

public struct ApiDateDecoder {
  /// Возвращает `nil` для даты-заглушки Anime 365.
  public static func decode(_ value: String) -> Date? {
    guard value != "2000-01-01 00:00:00" else { return nil }

    let formatter = Self.getDateFormatter()

    return formatter.date(from: value)
  }

  private static func getDateFormatter() -> DateFormatter {
    let dateFormatter = DateFormatter()

    dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    dateFormatter.timeZone = .init(identifier: "Europe/Moscow")
    dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"

    return dateFormatter
  }
}
