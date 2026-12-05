import Foundation
import OpenAPIRuntime

extension Client {
  public static func anime365(
    baseURL: URL,
    transport: any ClientTransport,
    middlewares: [any ClientMiddleware] = []
  ) -> Self {
    Self(
      serverURL: baseURL.appendingPathComponent("api", isDirectory: false),
      transport: transport,
      middlewares: middlewares,
    )
  }
}
