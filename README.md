<p align="center">
  <img src="Assets/TepUI-Banner.png" alt="TepUI — Write SwiftUI once. Ship native everywhere." width="100%" />
</p>

# TepUI

[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fvindhyadatascience%2FTepUI%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/vindhyadatascience/TepUI)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fvindhyadatascience%2FTepUI%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/vindhyadatascience/TepUI)

*Named after the Tepui Swift (`Streptoprocne phelpsi`).*

**Write SwiftUI once. Get native apps on Apple, Android (Jetpack Compose), Windows (WinUI 3) and Linux (GTK4 + libadwaita).**

On Apple platforms your app uses Apple's own SwiftUI, with nothing in between. Elsewhere TepUI runs the same Swift code and shows it with the system's own controls: no web view, and no imitation of another platform's look.

> **Status: early.** New apps are the best fit today. Existing apps usually need some changes first, mostly around frameworks that only Apple has, such as StoreKit and HealthKit. Until 1.0.0 a new minor version can change names that are TepUI's own; the [changelog](CHANGELOG.md) says which.

## Platforms

| Platform | Shown with | State |
| :--- | :--- | :--- |
| **iOS, iPadOS, macOS** | Apple's SwiftUI | Your code, unchanged |
| **Linux** | GTK4 + libadwaita | Checked in CI against live widgets ([details](Sources/TepGTK/README.md)) |
| **Android 9 and later**, phones, tablets and [the desktop](#android-on-the-desktop) | Jetpack Compose, Material 3 | Checked in CI with Compose, and with a release app on emulators ([details](Sources/TepAndroid/README.md)) |
| **Windows 10 and 11** | WinUI 3 | Checked in CI against live controls ([details](Sources/TepWinUI/README.md#status)) |

**[What works where](docs/conformance/COMPATIBILITY_MATRIX.md)** goes through more than 160 parts of SwiftUI on each platform. Every claim there names a check, and CI fails if that check didn't run and pass. It also lists the known gaps, what is untested, and how much of 26 existing apps compiles unchanged.

## Android on the desktop

Android now runs on large screens with windows, a mouse and a keyboard, and most phone apps aren't made for that. A SwiftUI app for the Mac or iPad already says what it needs there, and TepUI passes it on:

- **Windows of any size.** The layout follows as you resize: a sidebar and columns when there is room, one column when there isn't.
- **Several windows of one app**, with `openWindow`, and dragging from one into another.
- **A menu bar** from your `.commands` when there is a keyboard, and their shortcuts with or without it.
- **The mouse**: right-click menus, tooltips from `.help`, the wheel, and dragging that starts at once instead of after a long press.
- **The keyboard**: focus that you can see and move.

[`desktop_test.py`](Tests/AndroidDevice/desktop_test.py) checks windows, menus, mouse and dragging with a release app and a real pointer. It passes on the emulator of Android 17's desktop image, and the same scenarios (plus window tabs and Fieldbook) have been verified on a real Android laptop with mouse/trackpad, keyboard and multiple windows. It isn't part of CI yet.

## Start a new app

```bash
git clone https://github.com/vindhyadatascience/TepUI.git && cd TepUI
swift run tepui doctor                          # what is installed, and what is missing
swift run tepui init MyApp --dir ../MyApp       # an app for all platforms
cd ../MyApp && swift run
```

**[Getting Started](docs/GettingStarted.md)** covers what each platform needs and how to run the app there.

## Bring an existing app

Files that say `import SwiftUI` can stay as they are: off Apple platforms, TepUI provides modules of that name and of others, such as `Combine`, `Charts`, `SwiftData` and `PhotosUI`. How much else has to change depends mostly on the other frameworks that the app uses. In six apps we measured without fixing anything for them, 29% of the files compiled as they were; [the numbers for each app](docs/conformance/COMPATIBILITY_MATRIX.md#do-existing-apps-compile) show what stopped the rest.

```bash
swift run tepui adopt ../MyApp --dry-run     # reads MyApp.xcodeproj and says what would be made, and what needs work
swift run tepui adopt ../MyApp               # a Package.swift and an Android project beside it; no source file changes
```

1. Look up your app's imports in **[Moving off Apple-only frameworks](docs/AppleFrameworks.md)**, which has a path and sample code for each.
2. Follow **[Getting Started](docs/GettingStarted.md#3-choosing-your-import-strategy)**, or give a coding agent the **[`tepui-adopt` skill](.agents/skills/tepui-adopt/SKILL.md)** and its [guide](docs/AgentAdoptionGuide.md).
3. Run a debug build. It says in the console when a modifier is accepted but does nothing yet.

## What you get

- **The modules you import.** Off Apple platforms, TepUI provides `SwiftUI`, `SwiftData`, `Combine`, `Charts`, `PhotosUI`, `AVKit`, `MapKit`, `TipKit`, `StoreKit`, `CryptoKit`, `Security`, `AuthenticationServices`, `UserNotifications`, `CoreLocation`, `CoreMedia`, `CoreGraphics`, `CoreTransferable`, `UniformTypeIdentifiers`, `Accessibility`, `OSLog` and `os`. Each covers part of the original. `TepWebKit`, `TepUIKit` and `TepAppKit` have names of their own. See [a screen that uses them](Examples/DropInSwiftUISample/DropInSampleView.swift).
- **Native code where you want it.** A view, or a whole screen, can be written in Kotlin or C#, and get data from Swift and send some back ([`TepNativeViewRepresentable`](docs/conformance/scenes.md)). TepUI views can also be part of an existing Compose app.
- **Layouts that adapt.** `TepAdaptive` has a few views, such as `AdaptiveShell` and `AdaptiveTable`, that suit a phone as well as a desktop without `#if os(...)`.
- **Graphics on the GPU.** [`TepWebGPU`](Packages/TepWebGPU/README.md) is a package of its own for drawing with WebGPU, on every platform.
- **One tool for building and packaging.** `tepui` installs the Swift SDKs, builds for the other platforms, and makes `.dmg`, `.apk`, `.aab`, `.deb`, AppImage and Flatpak, and for Windows an installer or a ZIP that runs without installing anything ([Packaging](docs/Packaging.md)).

## How it works

```
                         Your SwiftUI code
                                │
              ┌─────────────────┴─────────────────┐
              ▼                                   ▼
       Apple platforms              Android, Windows, Linux
       Apple's SwiftUI          TepCore: state, layout, changes
                                                  │
                             ┌────────────────────┼────────────────────┐
                             ▼                    ▼                    ▼
                        TepAndroid            TepWinUI              TepGTK
                     Jetpack Compose          WinUI 3         GTK4 + libadwaita
```

`TepCore` keeps your views' state and works out what has changed, as SwiftUI does. A backend for each system then changes the native controls. Your Swift code is compiled for each platform; nothing is translated to Kotlin or C#. [The architecture](docs/RFC-0001-Architecture.md) explains more.

## Build TepUI itself

With Swift 6.2 or later (CI builds with 6.2 and tests with 6.3 and 6.4):

```bash
swift build
swift test
swift run CounterDemo

# On Linux with GTK4 + libadwaita installed, launch the native GNOME GUI demo:
swift run GTK4Demo
```

## Documentation

- **[Getting Started](docs/GettingStarted.md)**: set up a package, and run the app on each platform
- **[Moving off Apple-only frameworks](docs/AppleFrameworks.md)**: what to use instead of each, with sample code
- **[What works where](docs/conformance/COMPATIBILITY_MATRIX.md)**: per platform, from checks that run in CI
- **[Platform mappings](docs/PlatformMappings.md)**: which native control each view becomes
- **[SwiftData](docs/SwiftData.md)** and **[Localization](docs/Localization.md)** off Apple platforms
- **[Packaging](docs/Packaging.md)**: installers and store packages
- **[Guide for coding agents](docs/AgentAdoptionGuide.md)**, and the [`tepui-adopt` skill](.agents/skills/tepui-adopt/SKILL.md)
- **[Changelog](CHANGELOG.md)**: what each version brings
- **Inside TepUI**: [architecture](docs/RFC-0001-Architecture.md), [Android](Sources/TepAndroid/README.md) ([design](docs/RFC-0002-Android-Compose.md)), [Windows](Sources/TepWinUI/README.md), [Linux](Sources/TepGTK/README.md), and the [conformance cases](docs/conformance/README.md)

## Show that your app uses TepUI

[![Built with TepUI](Assets/built-with-tepui.svg)](https://github.com/vindhyadatascience/TepUI)

If you like, put this badge in your app's README:

```markdown
[![Built with TepUI](https://raw.githubusercontent.com/vindhyadatascience/TepUI/main/Assets/built-with-tepui.svg)](https://github.com/vindhyadatascience/TepUI)
```

## Contributing

Reports of what breaks help most right now. [CONTRIBUTING.md](CONTRIBUTING.md) says how to send one, how to build and test each platform, and what a change should keep to. Please report security problems [privately](SECURITY.md).

## License & Attribution

Licensed under the **Apache License 2.0**. See [LICENSE](LICENSE) and [NOTICE](NOTICE) for acknowledgments of Skip, SwiftCrossUI, `swift-winrt`, Adwaita for Swift and SwiftOpenUI, and for the bundled Fluent UI System Icons (MIT). TepUI is an independent project and is not affiliated with Skip Tools, Inc.
