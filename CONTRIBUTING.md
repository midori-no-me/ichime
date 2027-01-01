# Contributing

These guidelines cover platform support and project conventions for contributors.

## Design

Main idea is to make app feel as native as possible. Ichime is heavily inspired by native Apple apps such as Music, TV, Podcasts, and system apps too like System Settings. It uses native components as much as possible. Some UI elements are designed to resemble Apple's apps. 

## SwiftUI dependencies

Install shared services at the window root. Use shorthand environment keys for shared actions and observable dependencies, such as `@Environment(.reportAnalyticsEvent)`, `@Environment(.authSession)`, and `@Environment(.playbackPlayerRepository)`. Read immutable feature services by type, for example `@Environment(ShowDetailsService.self)`. Read the current site with `@Environment(.activeWebsite)` and set it on the destination when opening another site’s settings. Provide the environment dependencies when hosting a view in UIKit or rendering it in a standalone preview.

## Tab navigation

Each tab owns a separate `[AppRoute]` path. Register shared push destinations in `AppNavigationStack` and use `NavigationLink(value:)` to open them in the current tab. A show route can be created from its ID alone.

## Analytics

IchimeAnalytics owns the AppMetrica integration. Register its application delegate in the SwiftUI app and install `.analytics(profile:)` at the window root. Views report screen and playback events through `@Environment(.reportAnalyticsEvent)`.

## Video playback

VideoPlaybackKit has no dependencies on app features. Install `.videoPlayback()` at the SwiftUI window root and open media through `@Environment(.openVideo)`. The app supplies video metadata, optional WebVTT subtitles, and progress callbacks. The host target configures background audio for Picture in Picture and permits local HTTP playback through App Transport Security in its Info.plist.

Pass `showsSkipIntroButton: true` to `openVideo` to show the skip button for that playback session on Apple TV. The option defaults to `false`.

## Backward compatibility

Ichime supports only the latest major versions of iOS, iPadOS, and tvOS.

Major releases may introduce changes that are incompatible with previously stored data. Users may need to sign in again or reconfigure some settings.

Currently, the app is in active development. Storage keys and schema may be freely changed. Code should not account for backward compatibility.

## Platform considerations

Ichime provides first-class support for iOS, iPadOS, and tvOS.

### iOS

Fully support iPhone Duo, including its side toolbar. The scroll indicator must always appear between the toolbar and the edge of the screen. Treat any other placement as a bug.

### iPadOS

Keep screens usable and layouts intact as the window is resized.

### tvOS

Navigation on tvOS is focus-based. Make sure users always have a way to move focus. Use the `.focusSection()` modifier to help with navigation, especially in long horizontal sections. Avoid large gaps between focusable elements, as they can cause abrupt jumps or make some elements unreachable.

Use `.adaptiveSheet(item:)` for presentations that use a sheet on iOS and iPadOS. On tvOS, it presents the content with `.fullScreenCover` and presentation background. Set an explicit presentation background for screens that use `.fullScreenCover` directly.

Pressing the Back button on the remote can close the app when the tab bar has focus or when nothing has focus. Keep focus within the current screen so users can navigate back, including when the screen shows a `ProgressView` or `ContentUnavailableView`.

Use the default screen-edge padding provided by tvOS.

Use `CheckmarkedPicker` for inline pickers in forms and for navigation-link pickers. SwiftUI leaves the selected option unmarked in these presentations on tvOS, so the wrapper adds a checkmark. Menu pickers already show the selected option. Keep the wrapper's API compatible with SwiftUI's `Picker` so call sites can switch by changing only the type name.

On tvOS, paginated sections load more content as users scroll, and their titles stay outside the focus order. On iOS and iPadOS, these sections display the first page. Users can tap the section title to view more.

Use `.navigationTitle` only in `.fullScreenCover` on tvOS. Elsewhere, use `Section` with `SectionHeader` where a title is needed.

Use `List` on tvOS in the search tab and in modal presentations, including `.adaptiveSheet(item:)` and `.fullScreenCover`. `List` must be the root content of the presented view. If the modal uses a `NavigationStack`, place the `List` directly inside it. Do not wrap the `List` in a layout container such as `ZStack`. In `.fullScreenCover`, keep `Form` directly inside the `NavigationStack` as well to avoid display issues with navigation titles and toolbars.

Use `.toolbar` only in modal presentations on tvOS. Keep `Menu` out of toolbar items because a tvOS bug prevents menus from opening there. Use either `Text` alone or `Image` alone as a toolbar button's content. Do not use `Label` or `Button` initializers that combine a title with an image because of tvOS bugs.

### Other platforms

Written code should not account for platforms that are not supported by the app.

## Sideloading

Ichime is distributed for sideloading on Apple devices. There is no App Store or TestFlight distribution. The published `.ipa` file is unsigned. Users install it through tools such as appdb or SideStore, which handle signing. Use APIs whose required entitlements are available to free developer accounts.

Sideloading tools may assign different bundle and App Group identifiers. Account for these changes in the app.

## Platform conditionals

For platform conditionals with two branches, put the tvOS-specific code under `#if os(tvOS)` and the default implementation under `#else`.

## Swift package dependencies

Pin every remote dependency declared in a `Package.swift` manifest with `exact:` (for example, `exact: "1.7.8"`). When updating dependencies, regenerate the affected `Package.resolved` files.

## External APIs

Use open enums for values returned by external APIs, including GraphQL and REST APIs. Decode known values into their corresponding cases and let the rest of the response decode when the server adds a new value. Keep the original value in an associated case such as `.unknown(String)` when the app can use it. Otherwise, use a fallback case in the response model or map the value to `nil` in the app model.

For example, the Shikimori GraphQL client preserves unrecognized relation kinds as `.unrecognized(String)` and uses a plain `.unrecognized` case for ratings and origins.

### OpenAPI

Run `make gen-anime365` or `make gen-shikimori` after editing the corresponding OpenAPI specification. Both commands use the generator version pinned in Anime365Kit.

Declare a closed schema that lists the known values and a companion schema with the `Open` suffix. In the open schema, use `anyOf` with a reference to the closed enum first and its underlying scalar type second. Reference the open schema from response fields. When mapping the generated Swift model, check the closed enum branch first and use the scalar branch for unrecognized values.

## Comments

Write comments in English.
