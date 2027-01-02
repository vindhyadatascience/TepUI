# Releasing TepUI

Versions are plain numbers, such as `0.1.0`, with no `v` before them: the tag is the version that packages ask for, and the address
where `tepui package` finds the launcher for Windows.

1. By hand, run the workflow *Windows on ARM64* on `main`; the other checks run for every change.
2. In one commit on `main`, set the version in
   - `TepCLI.version` (`Sources/TepCLICore/TepCLI.swift`),
   - `docs/GettingStarted.md`,
   - `version` in `Sources/TepAndroid/Android/build.gradle.kts`, and where `dev.tepui:tepui-android` is asked for (`git grep`),
   - the heading in `CHANGELOG.md`, with the date.

   Wait for CI.
3. Make a **draft** of the release, with its part of the changelog as the text:
   `gh release create 0.1.0 --draft --target main --title 0.1.0 --notes-file <file>`
4. Run the workflow *Build TepWinUI.Host Runtime Pack* with that version. It attaches `TepWinUI-Host-win-x64.zip` and
   `TepWinUI-Host-win-arm64.zip` to the draft.
5. Publish the draft, which makes the tag.
6. In a new folder, try `tepui init` and package the app for each system. Linux or a Mac downloads the launcher for Windows, so make an
   installer there too, with `--swift-dll` and without `--host-pack`, into a folder that doesn't exist yet, and install it on Windows.
