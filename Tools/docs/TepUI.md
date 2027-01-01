# TepUI

@Metadata {
    @TechnologyRoot
}

Write SwiftUI once. Get native apps on Apple, Android, Windows and Linux.

## Overview

On Apple platforms your app uses Apple's own SwiftUI. On Android, Windows and Linux, TepUI runs the same Swift code and shows it with Jetpack Compose, WinUI 3 and GTK 4.

These pages are about what is different from that: how to set up a package, what stands in for Apple's other frameworks, and how to ship. For the views and modifiers themselves, read [Apple's documentation of SwiftUI](https://developer.apple.com/documentation/swiftui), then look up in <doc:COMPATIBILITY_MATRIX> how far each of them works on the other platforms.

TepUI needs Swift 6.2 or later, and Swift 6.4.4 for Android. The [source, changelog and issues](https://github.com/vindhyadatascience/TepUI) are on GitHub.

## Topics

### Start here

- <doc:GettingStarted>
- <doc:COMPATIBILITY_MATRIX>

### Bring an existing app

- <doc:AppleFrameworks>
- <doc:SwiftData>
- <doc:Localization>
- <doc:AgentAdoptionGuide>

### Ship it

- <doc:Packaging>

### How it works

- <doc:PlatformMappings>
- <doc:RFC-0001-Architecture>
- <doc:RFC-0002-Android-Compose>
