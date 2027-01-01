import ProjectDescription

let developmentTeam = Environment.developmentTeam.getString(default: "")
let anime365AppID = Environment.anime365AppId.getString(default: "")
let shikimoriOAuthClientID = Environment.shikimoriOauthClientId.getString(default: "")
let appMetricaAPIKey = Environment.appmetricaApiKey.getString(default: "")
let appVersion = Environment.appVersion.getString(default: "1.0")
let buildNumber = Environment.buildNumber.getString(default: "1")

private func ichimeSettings() -> SettingsDictionary {
  var ichimeSettings: SettingsDictionary = [
    "ASSETCATALOG_COMPILER_LAUNCHIMAGE_NAME": "",
    "CURRENT_PROJECT_VERSION": .string(buildNumber),
    "ENABLE_USER_SCRIPT_SANDBOXING": "NO",
    "MARKETING_VERSION": .string(appVersion),
    "OTHER_LDFLAGS": "$(inherited) -ObjC",
    "SWIFT_VERSION": "6.0",
  ]

  if !developmentTeam.isEmpty {
    ichimeSettings["DEVELOPMENT_TEAM"] = .string(developmentTeam)
  }

  return ichimeSettings
}

let project: Project = .init(
  name: "Ichime",
  options: .options(defaultKnownRegions: ["ru"], developmentRegion: "ru"),
  targets: [
    .target(
      name: "Ichime",
      destinations: [.iPhone, .iPad, .appleTv],
      product: .app,
      bundleId: "dev.midorinome.ichime",
      deploymentTargets: .multiplatform(iOS: "27.2", tvOS: "27.2"),
      infoPlist: .extendingDefault(with: [
        "Anime365AppID": .string(anime365AppID),
        "ShikimoriOAuthClientID": .string(shikimoriOAuthClientID),
        "AppMetricaAPIKey": .string(appMetricaAPIKey),
        "CFBundleShortVersionString": "$(MARKETING_VERSION)",
        "CFBundleVersion": "$(CURRENT_PROJECT_VERSION)",
        "NSAppTransportSecurity": ["NSAllowsLocalNetworking": true],
        "UIBackgroundModes": ["audio"],
        "UILaunchScreen": ["UIColorName": "", "UIImageName": ""],
        "UIApplicationSceneManifest": ["UIApplicationSupportsMultipleScenes": false],
      ]),
      resources: ["Resources/Settings.bundle"],
      buildableFolders: ["Ichime/Sources", "Ichime/Resources"],
      dependencies: [
        .external(name: "Anime365Kit"),
        .external(name: "Collections"),
        .external(name: "InfuseKit"),
        .external(name: "IchimeAnalytics"),
        .external(name: "IchimeAuthSession"),
        .external(name: "IchimeCore"),
        .external(name: "IchimeLibrary"),
        .external(name: "IchimeSettings"),
        .external(name: "IchimeShow"),
        .external(name: "IchimeShowCatalog"),
        .external(name: "IchimeShowDetails"),
        .external(name: "IchimeShowEpisode"),
        .external(name: "IchimeUtils"),
        .external(name: "OpenAPIRuntime"),
        .external(name: "SenPlayerKit"),
        .external(name: "VidHubKit"),
        .external(name: "VideoPlaybackKit"),
        .external(name: "VLCKit"),
      ],
      settings: .settings(base: ichimeSettings()),
      additionalFiles: [
        ".editorconfig",
        ".env",
        ".env.example",
        ".gitignore",
        ".periphery.yml",
        ".swift-format",
        ".swiftformat",
        ".swiftlint.yml",
        "AGENTS.md",
        "CONTRIBUTING.md",
        "Makefile",
        "Modules/Anime365Kit/openapi-generator-config.yaml",
        "Modules/Anime365Kit/openapi.yaml",
        "Modules/ShikimoriKit/openapi-generator-config.yaml",
        "Modules/ShikimoriKit/openapi.yaml",
        "Modules/VideoPlaybackKit/README.md",
        "README.md",
      ],
    ),
    .target(
      name: "Periphery",
      destinations: .macOS,
      product: .framework,
      bundleId: "",
      sources: [],
      scripts: [
        .pre(
          script: """
            unset SWIFT_INSTALL_MODULE_FOR_DEPLOYMENT
            unset TEST_FRAMEWORK_SEARCH_PATHS
            unset TEST_LIBRARY_SEARCH_PATHS

            if command -v periphery >/dev/null 2>&1; then
              PERIPHERY=periphery
            elif [ -x /opt/homebrew/bin/periphery ]; then
              PERIPHERY=/opt/homebrew/bin/periphery
            elif [ -x /usr/local/bin/periphery ]; then
              PERIPHERY=/usr/local/bin/periphery
            else
              echo "warning: periphery not found, run 'brew install periphery'"
              exit 0
            fi

            cd "$SRCROOT"
            "$PERIPHERY" scan --format xcode -- -destination "generic/platform=iOS Simulator"
            """,
          name: "Periphery",
          basedOnDependencyAnalysis: false,
        )
      ],
      settings: .settings(base: [
        "ENABLE_USER_SCRIPT_SANDBOXING": "NO",
        "DEFINES_MODULE": "NO",
      ]),
    ),
  ],
)
