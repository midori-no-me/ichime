import Foundation
import OpenAPIRuntime

extension Client {
  public static func anime365(
    transport: any ClientTransport,
    middlewares: [any ClientMiddleware] = []
  ) -> Self {
    Self(
      serverURL: URL(string: "https://smotret-anime.app/api")!,
      transport: transport,
      middlewares: middlewares,
    )
  }
}
