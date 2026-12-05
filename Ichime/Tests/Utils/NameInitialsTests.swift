import Testing

@testable import Ichime

@Test(arguments: [
  ("lupa pupa", "LP"),
  ("Lupa", "L"),
  ("Lupa Pupa Tupa", "LP"),
  ("  lupa\t\npupa  ", "LP"),
  ("élodie жукова", "ÉЖ"),
  ("", ""),
  (" \t\n ", ""),
])
func extractsNameInitials(fullName: String, expected: String) {
  #expect(initials(from: fullName) == expected)
}
