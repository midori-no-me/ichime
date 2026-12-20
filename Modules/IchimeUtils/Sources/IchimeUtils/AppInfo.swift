import Foundation

public enum AppInfo {
  public static let name =
    Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
    ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
    ?? "Ichime"

  public static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0"

  public static let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"

  public static let userAgent = "\(Self.name)/\(Self.version) (\(Self.build))"

  #if DEBUG
    public static let isDebugBuild = true
  #else
    public static let isDebugBuild = false
  #endif
}
