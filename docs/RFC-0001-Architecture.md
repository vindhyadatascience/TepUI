# RFC-0001: TepUI Architecture

- **Status:** built. This page describes TepUI as it is; what works on which platform is in [What works where](conformance/COMPATIBILITY_MATRIX.md).
- **Android in detail:** [RFC-0002](RFC-0002-Android-Compose.md)

## 1. Goals

1. **Nothing in between on Apple platforms.** There, `import TepUI` is Apple's own SwiftUI. No views are wrapped, and nothing of TepUI's engine runs.
2. **SwiftUI's names and signatures elsewhere**, so that the same source compiles for Android, Windows and Linux.
3. **The controls of each system**: Jetpack Compose with Material 3, WinUI 3, and GTK4 with libadwaita. They bring the system's look, keyboard handling and accessibility.
4. **Meaning before pixels.** A `NavigationSplitView`, a `.toolbar` or a `.sheet` says what an app wants. Each system shows that in its own way, not as a copy of iOS.
5. **One engine, thin backends.** State, identity, diffing and observation are solved once, in Swift. A backend only makes and changes native controls.

## 2. The reconciler

WinUI 3 and GTK4 keep a tree of controls that a program changes step by step. Making that tree anew for each change would lose the focus, the scroll position, the text cursor and running animations. So `TepCore` compares and patches:

```
SwiftUI view values (made anew for each update)
            │
            ▼
  TepCore
    1. Identity: the path in the tree, and explicit ids
    2. State and environment (@State, @Environment)
    3. Observation (@Observable)
    4. Comparison: mount, patch, unmount
            │  only what changed
            ▼
  TepBackend
    ├─ TepAndroid   Jetpack Compose
    ├─ TepWinUI     WinUI 3
    ├─ TepGTK       GTK4 + libadwaita
    └─ MockBackend  TepUI's own tests
```

- **Main actor.** Views, the reconciler and the backends are isolated to it. On each platform it is the thread of the user interface.
- **Identity.** Each node has a path: its parent's, its place among the children, its type, and an explicit `.id(…)` or the id of a `ForEach` element. The same identity and type means an update in place, which keeps state, focus and scroll position. Another type or id, as when an `if` takes its other branch, ends the old subtree and starts a new one.
- **Small patches.** A widget's description is `Equatable`. The backend hears of a widget only if its description changed.
- **Small updates.** A change of `@State` marks the view that owns it. What a `body` reads from an `@Observable` model marks that view when it changes. Marked views are collected, and updated from the top down in one go.

## 3. State

| | How it works |
| :--- | :--- |
| `@State` | kept in the view's node, for as long as the node has the same identity |
| `@Binding` | a pair of functions that read and write the owner's value |
| `@Environment` | values handed down the tree; `@Entry` adds own ones |
| `@Observable`, `@Bindable` | Swift's `withObservationTracking` around each `body` |
| `@AppStorage` | a `PreferencesStore`, by default `UserDefaults`: a file in `%LOCALAPPDATA%` on Windows, in `~/.config` on Linux, and among the app's own files on Android. `.environment(\.preferencesStore, …)` names another |
| `@FocusState` | the native focus of the control |

## 4. Layout

In SwiftUI a parent proposes a size, the child chooses its own, and the parent places it. Each toolkit measures and arranges in two similar steps, so TepUI's layout runs inside the toolkit, where the real sizes of texts and controls are known: custom panels in WinUI 3 (`TepStackLayoutPanel`, `TepLazyGridPanel`), layout managers in GTK4, and `Layout` composables in Compose. They follow the same rules for flexible views, priorities and alignment, and the [conformance cases](conformance/README.md) hold all of them to what SwiftUI does.

## 5. The backends

**Windows (`TepWinUI`).** The app's Swift code is a DLL with a small C interface. A host in C# on .NET 10 and the Windows App SDK loads it, makes the WinUI 3 controls and passes events back. The host has no app logic. `tepui package` puts .NET, the Windows App SDK and Swift's runtime beside the app, so nothing else has to be installed. [Tools/winui-projections](../Tools/winui-projections) is an experiment towards a host in Swift; the backend doesn't use it. [More](../Sources/TepWinUI/README.md)

**Linux (`TepGTK`).** Swift calls GTK4 and libadwaita directly, through the C module `CGTK4Adwaita`. There is no second process or language. Colors, fonts and corners are CSS on single widgets, on top of the user's Adwaita theme. [More](../Sources/TepGTK/README.md)

**Android (`TepAndroid`).** The Swift code is compiled for the device, and a Kotlin library shows it with Jetpack Compose. [More](../Sources/TepAndroid/README.md), and [the design](RFC-0002-Android-Compose.md)

Every backend collects the changes of an update and applies them together, on the system's main loop.

## 6. Imports

`import TepUI` is Apple's SwiftUI on Apple platforms, and `TepCore` with the backend of the platform elsewhere. Code that says `import SwiftUI` compiles unchanged, either with TepUI's product of that name or with Swift's module aliases. [Getting Started](GettingStarted.md#3-choosing-your-import-strategy) compares the two.

`canImport(SwiftUI)` is then true everywhere. Code that is only for Apple platforms needs `#if os(iOS) || os(macOS)`.
