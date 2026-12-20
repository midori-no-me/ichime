import Foundation

public enum PremiereDateFormatter {
  public static func style(_ dateStyle: Date.FormatStyle.DateStyle) -> Date.FormatStyle {
    Date.FormatStyle(date: dateStyle, time: .omitted, timeZone: TimeZone(secondsFromGMT: 0)!)
  }
}
