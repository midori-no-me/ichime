import Foundation

public enum ShowScoreFormatter {
  public static func string(for score: Double) -> String {
    score.formatted(
      .number
        .locale(Locale(identifier: "en_US_POSIX"))
        .precision(.fractionLength(2))
        .grouping(.never)
    )
  }
}
