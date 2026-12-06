import SwiftUI
import IchimeAuthSession

extension AuthSession {
  static func animated() -> AuthSession {
    AuthSession { update in
      withAnimation {
        update()
      }
    }
  }
}
