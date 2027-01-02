# Contributing to TepUI

Thank you for taking a look. TepUI is young, and what helps most right now is hearing where it breaks: a view that looks wrong, SwiftUI code that doesn't compile, a step in a guide that doesn't work.

Everyone here follows the [code of conduct](CODE_OF_CONDUCT.md).

## Report a problem

[Open an issue](https://github.com/vindhyadatascience/TepUI/issues/new/choose). The best report is a small view that shows the problem, with the platform and what SwiftUI does with the same code on a Mac or iPhone. First check [what works where](docs/conformance/COMPATIBILITY_MATRIX.md), which lists the known gaps.

Please report security problems [privately](SECURITY.md).

## Change something

Small fixes can come as a pull request right away. For anything larger, such as a new view, a dependency or a change to the API, please open an issue first, so that nobody does work that can't be merged.

What a change should keep to:

- **SwiftUI is the reference.** The same code should do what it does on Apple's platforms. If you can, try it there and say what you saw. Names and signatures are Apple's.
- **Native controls.** Each platform shows its own controls and follows its own guidelines, not the look of another.
- **Honest gaps.** What isn't supported on a platform should say so in a debug build, not fail silently.
- **The smallest design that does it.** A rare case can be left out, if the documentation says so.
- **One subject per pull request**, with a test that fails without the change where that is possible. For what can be seen, add a picture.

A change for one platform only is welcome. Say which ones you couldn't try.

## Find your way

| Where | What |
| :--- | :--- |
| `Sources/TepCore` | State, layout and SwiftUI's API, shared by all platforms |
| [`Sources/TepAndroid`](Sources/TepAndroid/README.md) | Jetpack Compose, in Kotlin |
| [`Sources/TepWinUI`](Sources/TepWinUI/README.md) | WinUI 3, in C# |
| [`Sources/TepGTK`](Sources/TepGTK/README.md) | GTK4 and libadwaita, in Swift with some C |
| `Sources/TepCLI`, `Sources/TepCLICore` | The `tepui` command |
| [`docs/conformance`](docs/conformance/README.md) | What each part of SwiftUI should do, and the checks for it |

[The architecture](docs/RFC-0001-Architecture.md) explains how these work together, and [Releasing](docs/Releasing.md) how a version comes out.

## Build and test

You need Swift 6.2 or later. The shared code can be tested on a Mac, Linux or Windows:

```bash
swift build
swift test
```

**Linux.** With the packages below (Ubuntu 24.04), `swift test` also checks live GTK widgets. The harness opens the demo views in real windows and saves pictures of them.

```bash
sudo apt-get install pkg-config libgtk-4-dev libadwaita-1-dev xvfb xdotool
export GSK_RENDERER=cairo GDK_DISABLE=gl,vulkan   # OpenGL doesn't go with tests that change threads
xvfb-run -a swift test
xvfb-run -a swift run GTK4Harness --scenario all --out /tmp/gtk4-harness
```

**Android.** With JDK 17 or later, Gradle 9.6 or later and the Android SDK:

```bash
gradle -p Sources/TepAndroid/Android testDebugUnitTest
```

**Windows.** With the .NET 10 SDK:

```bash
dotnet test Sources/TepWinUI/WinUIHost/TepWinUI.Core.Tests/TepWinUI.Core.Tests.csproj
```

**Whole apps.** `Tests/Apps` has small apps, and the steps that a person would take in them. `make.sh` makes one; `use.py linux` or `use.py android` then uses it by the names that a screen reader gets.

You don't need all of these. CI runs every platform for a pull request; for your first one, a maintainer has to start it.

If you add a check for a part of SwiftUI, name it in `Tools/compatibility/evidence.txt` and run `python3 Tools/compatibility/scorecard.py render`, which updates the list of what works.

## Coding agents

You may use them; much of TepUI is written with them. You answer for what you send in: read it, run it, and say what you tested yourself.

`AGENTS.md`, `CLAUDE.md` and the `bd` task list in them are for the maintainers' own sessions. Contributors need none of that: use GitHub's issues and pull requests.

## License

Contributions are under the [Apache License 2.0](LICENSE), as its section 5 says. Only send in what you have the right to. If you adapt code from another project, say so in the pull request, keep its copyright notice, and add it to [NOTICE](NOTICE).
