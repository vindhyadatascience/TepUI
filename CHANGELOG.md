# Changelog

TepUI follows [semantic versioning](https://semver.org). Until 1.0.0, a new minor version (0.2.0) can change names that are
TepUI's own, and says so here; a patch version (0.1.1) doesn't. The names and signatures of SwiftUI stay those of SwiftUI.

## Not released yet

- New: `import CryptoKit` works off Apple platforms, with the product and the trait `CryptoKit`, which bring Apple's swift-crypto. Without the trait nothing is downloaded.
- New: `import UserNotifications` works on Android, Windows and Linux for [local notifications](docs/AppleFrameworks.md#notifications).
- New: `import Security` keeps [passwords and tokens](docs/AppleFrameworks.md#secrets) in the vault of Android, Windows or the Linux desktop.
- New: `import AuthenticationServices` for [sign-in through the browser](docs/AppleFrameworks.md#signing-in), with `ASWebAuthenticationSession` and `webAuthenticationSession`.
- New: `CLLocationManager` and `CLLocationUpdate` find [the device](docs/AppleFrameworks.md#location) on Android and Linux.
- New: `CLGeocoder` on Android, and `MKMapItem.openInMaps` opens directions if its launch options ask for them.
- New: [PDF files](docs/AppleFrameworks.md#pdf-files) written by `UIGraphicsPDFRenderer`, `UIGraphicsBeginPDFContextToData`, `ImageRenderer.render` and `CGContext`, and strings drawn into them.
- Fixed: `SortDescriptor(\.date)` for a `@Model` didn't compile in a module that is on the main actor by default, as Xcode sets up new apps.
- Fixed: `tepui adopt` names files that have a branch for UIKit and one for AppKit but none for other systems, and adds `TepUIKit` for them.
- Fixed: on Android, a `NavigationSplitView` with three columns never showed the third in windows between 600 and 840 dp wide.
- Android: menus close with Escape at once, files dropped from other apps are copied without stopping the app, and an app can have an activity class of its own for its other windows (`secondaryWindowActivityClass`).

## 0.1.2 (2027-01-02)

- Fixed: TepUI didn't compile with Swift 6.2, which the documentation says is enough. CI now builds with it.
- Fixed: building the whole package for Android, or with Xcode 26.4 for the Mac, stopped at a demo and at the command line tool.
- The product `TepUI` also builds for Apple TV and Apple Watch, for code that an app shares with those. They use Apple's SwiftUI.

## 0.1.1 (2027-01-02)

- Fixed: on a Mac or Linux, `tepui package --target windows` without `--host-pack` couldn't save the launcher that it downloads.

## 0.1.0 (2027-01-01)

The first release.

- **SwiftUI on Android, Windows and Linux**, shown with Jetpack Compose, WinUI 3 and GTK4 + libadwaita. On Apple platforms an
  app uses Apple's own SwiftUI. [What works where](docs/conformance/COMPATIBILITY_MATRIX.md) lists each part with the check
  that proves it, and the known gaps.
- **Modules with the names that apps import**: `SwiftUI`, `SwiftData`, `Combine`, `Charts`, `PhotosUI`, `AVKit`, `MapKit`,
  `TipKit`, `StoreKit` and [more](README.md#what-you-get). Each covers part of the original.
- **Desktops**: several windows, menus with shortcuts, toolbars, the mouse and drag and drop, also on Android's desktop.
- **Native code inside**: a view or a whole screen in Kotlin or C#, and TepUI views in a Compose app.
- **The `tepui` command** makes a new app (`init`) with an Xcode project for iPhone and iPad, takes over an Xcode project (`adopt`), and runs and packages the app for
  each platform.
- **`TepAdaptive`** for layouts that suit phones and desktops, and the separate package
  [`TepWebGPU`](Packages/TepWebGPU/README.md) for drawing on the GPU.

Not in this release: 3D charts, shader effects (`.colorEffect` and its like), and the web.

If you used TepUI from its main branch before this release: `TepPlatformURLOpener` is no longer public (use `openURL` or
`NSWorkspace.shared.open`), nor is `installMultiWindowHooks()`, which a Windows host of your own no longer has to call.
