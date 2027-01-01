# RFC-0002: Android and Jetpack Compose

- **Status:** built. This page explains the design of `TepAndroid`; what works is in [What works where](conformance/COMPATIBILITY_MATRIX.md).
- **Companion to:** [RFC-0001: TepUI Architecture](RFC-0001-Architecture.md)

## 1. Why Android has the same engine

[Skip](https://skip.dev) also runs Swift on Android, with an implementation of SwiftUI for Android alone. It covers part of SwiftUI, and asks for code of its own for Android where a part is missing. An app that uses much of SwiftUI can end up with a second interface that way, written in Swift but still a second one.

TepUI is meant to need only one. It uses one implementation in Swift, `TepCore`, for Android, Windows and Linux. State, identity, observation and the adaptive containers are the same code on all three, so an app behaves alike on them, and a fix helps each. The official Swift SDK for Android compiles it for the device; no Swift is translated to Kotlin.

## 2. How an update travels

Jetpack Compose is reactive itself: it draws again what depends on a state that changed. So the Kotlin side only has to hold the current description of each widget.

1. `ComposeBackend` in Swift collects what an update creates, changes, moves and removes.
2. At the end of the update this goes to Kotlin in one call through JNI, not in one for each property.
3. `TepStore` keeps each widget in a state of its own. A change draws that widget again, not its neighbors.
4. A tap or a typed character calls Swift once. The answer to that call is the batch of changes it led to. Work that ends later, such as a `.task`, wakes Android's main looper.

## 3. What the containers become

| | Narrow (phone) | Wide (tablet, desktop, unfolded) |
| :--- | :--- | :--- |
| `TabView`, `AdaptiveShell` | `NavigationBar` below 600 dp | `NavigationRail`, and a `PermanentNavigationDrawer` from 1360 dp (840 dp with `.sidebarAdaptable`) |
| `NavigationSplitView` | one column at a time | columns beside each other |
| `NavigationStack` | `TopAppBar` with Back | the same |
| `AdaptiveTable` | a `List` with rows of two lines | a `List` under a header of buttons that sort |
| `AdaptiveActionBar` | a row of buttons | the same, with shortcuts and hints where there is a keyboard and a pointer |
| `.sheet` | `ModalBottomSheet` | a dialog in the middle |
| `.alert` | `AlertDialog` | the same |

[Platform mappings](PlatformMappings.md) lists the single controls.

## 4. Beside Kotlin and Skip

- **A TepUI screen in a Compose app:** `TepComposeHost(store, bridge)` is an ordinary composable. An activity can also extend `TepActivity`.
- **A Compose screen or view in a TepUI app:** `TepNativeViewRepresentable` shows what a Kotlin factory makes, such as a camera preview or a sign-in button.
- **From Skip:** the two can live in one app, so screens can move one at a time. Code that was under `#if !SKIP` because it is for Apple platforms needs `#if os(iOS) || os(macOS)`: off Apple platforms `SKIP` isn't defined in TepUI's builds.
