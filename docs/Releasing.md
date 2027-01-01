# Releasing TepUI

Versions are plain numbers, such as `0.1.0`, with no `v` before them: the tag is the version that packages ask for, and the address
where `tepui package` finds the launcher for Windows.

1. In one commit on `main`, set the version in `TepCLI.version` (`Sources/TepCLICore/TepCLI.swift`), in `docs/GettingStarted.md`,
   and the date in `CHANGELOG.md`. Wait for CI.
2. Make a **draft** of the release, with its part of the changelog as the text:
   `gh release create 0.1.0 --draft --target main --title 0.1.0 --notes-file <file>`
3. Run the workflow *Build TepWinUI.Host Runtime Pack* with that version. It attaches `TepWinUI-Host-win-x64.zip` and
   `TepWinUI-Host-win-arm64.zip` to the draft.
4. Publish the draft, which makes the tag. In a new folder, try `tepui init` and `tepui package --target windows`.
