import IchimeAuthSession
import SwiftUI

extension AuthSession {
  static func animated() -> AuthSession {
    AuthSession { update in
      withAnimation {
        update()
      }
    }
  }
}
