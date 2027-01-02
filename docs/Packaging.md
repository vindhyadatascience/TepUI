# Packaging

`tepui package` makes the files that you give to others. This page goes through each system, and ends with
[a workflow](#5-all-packages-in-ci) that makes all of them for a release.

| For | Formats | Made on |
| --- | --- | --- |
| [macOS](#1-macos-and-ios) | `app`, `dmg` | a Mac |
| [iOS](#1-macos-and-ios) | `app`; for the App Store with Xcode | a Mac |
| [Linux](#2-linux-packaging) | `deb`, `appimage` | Linux, or a Mac with Docker |
| | `flatpak` | Linux |
| [Windows](#3-windows-packaging-winui-3) | `nsis` (an installer), `zip` | Windows. Linux or a Mac with the app's library built on Windows |
| [Android](#4-android-packaging) | `apk`, `aab` | Linux, a Mac or Windows |

`tepui doctor` says what is missing on your computer. Add `--dry-run` to see the commands without running them. In the package that
`tepui init MyApp` made:

```bash
tepui package --target macos --arch universal --format dmg --product MyApp --bundle-id com.example.myapp
tepui package --target linux --format deb --product MyApp --bundle-id com.example.myapp
tepui package --target windows --format nsis --product MyAppBridge --app-name MyApp   # on Windows
tepui package --target android
```

| Option | Without it |
| --- | --- |
| `--version 1.2.3` | 1.0.0; on Android what the project says |
| `--bundle-id com.example.myapp` | `dev.tepui.<name>`: set your own before you publish, as it can't change later |
| `--app-name "My App"` | the product's name |
| `--publisher "Example Ltd"` | the app's name. Windows' list of apps and the `.deb` show it |
| `--icon <file>` | a placeholder; on Windows first the package's `AppIcon`. `.icns` for macOS, `.ico` for Windows, a PNG of 512 × 512 for Linux |
| `--arch arm64`, `x86_64` | the processor of your computer for its own system, else `x86_64` for Linux and Windows and `arm64` for the others. `universal` is for macOS, the iOS simulator and Android |
| `--out <folder>` | `dist` |

---

## 1. macOS and iOS

The app for macOS is signed "ad hoc" unless you name a certificate. That is enough on your own Mac. On others, macOS says that it can't
check the app, and people have to allow it in System Settings. To avoid that, sign it with a *Developer ID Application* certificate of
your Apple developer account, and let Apple notarize it:

```bash
tepui package --target macos --arch universal --format dmg --product MyApp --bundle-id com.example.myapp \
  --sign "Developer ID Application: Example Ltd (TEAMID1234)"
xcrun notarytool submit dist/MyApp-universal.dmg --keychain-profile <profile> --wait
xcrun stapler staple dist/MyApp-universal.dmg
```

`xcrun notarytool store-credentials` makes the profile once. An app that needs entitlements, such as one for the Mac App Store, and
an app for iOS is best archived and sent from Xcode. `tepui init` makes the project for iOS, `iOS/MyApp-iOS.xcodeproj`.
`tepui package --target ios-simulator` (or `ios`, unsigned) builds it without opening Xcode, into `dist/ios-simulator`.

---

## 2. Linux Packaging

`tepui package --target linux` builds the app and collects the binary, the resources of its targets (`Bundle.module`), the Swift libraries, a desktop entry, an icon and the data that software centers show. On a Linux machine of the same architecture it uses that machine's tools (below). On a Mac, or with `--container <image>`, it builds in a Docker container made from `swift:6.4.2-noble`; the first time takes a few minutes. `--arch` chooses the processor. Give `--icon` a 512×512 PNG: without one the app gets a plain blue placeholder.

```bash
# What a Linux machine needs, here for Ubuntu 24.04
sudo apt install libgtk-4-dev libadwaita-1-dev pkg-config dpkg-dev desktop-file-utils librsvg2-common
```

An AppImage made without a container also needs [`appimagetool`](https://github.com/AppImage/appimagetool) on the PATH.

| Format | GTK and libadwaita | Runs on |
| --- | --- | --- |
| `flatpak` | from the GNOME 51 runtime, which Flatpak installs | any distribution with Flatpak |
| `deb` | from the system, as a dependency | the distribution release it was built on, and newer |
| `appimage` | in the file (about 60 MB) | desktops with a C library as new as the build machine's (glibc 2.38 with the default container) |

CI makes all three for a new app and opens them: the `.deb` and the AppImage on an Ubuntu without Swift and GTK, the Flatpak with GNOME's runtime. To do the same for a change to the packager: `Tests/LinuxPackages/test.sh arm64 <empty folder>` (or `x86_64`), and on Linux `Tests/LinuxPackages/flatpak.sh`.

**`.deb`:** the dependencies and their versions come from the libraries the build uses (`dpkg-shlibdeps`). The least are GTK 4.10 and libadwaita 1.5. `libsecret-1-0`, for apps that keep [secrets](AppleFrameworks.md#secrets), is recommended.

**AppImage:** graphics drivers, the C library and fonts come from the system. Without FUSE, start it with `APPIMAGE_EXTRACT_AND_RUN=1`.

**Flatpak:** it has to be built on Linux:

```bash
sudo apt install flatpak flatpak-builder elfutils
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
swift run tepui package --target linux --format flatpak --product MyApp --bundle-id com.example.myapp
flatpak install --user dist/MyApp-x86_64.flatpak
flatpak run com.example.myapp
```

The sandbox allows the display, graphics and the network. File dialogs (`fileImporter` / `fileExporter`) work through `xdg-desktop-portal`, without access to the user's files. For Flathub, start from the generated manifest in `dist/<name>-flatpak/` and complete the generated `.metainfo.xml`: a description, a homepage, the license and screenshots. Flathub builds apps from their source, so the manifest also has to say where that is.

---

## 3. Windows Packaging (WinUI 3)

An installer or a ZIP is the simplest way to give an app to others. An MSIX package is for the Microsoft Store, and is made by hand from the ZIP.

On Windows this needs Swift, the .NET 10 SDK, and for an installer [NSIS](https://nsis.sourceforge.io). The package is for the processor of the PC that makes it.

### 3.1 Installer and ZIP

`tepui package --target windows --format zip` makes one on Windows, for the package in the current folder. It builds the app's
library and TepUI's launcher, and adds Swift's runtime and the resources of the package. The first time takes long, 15 minutes or more
on some PCs, and says little meanwhile: all of TepUI is compiled for release. With `--format nsis` and
[NSIS](https://nsis.sourceforge.io) 3.06 or newer on the PATH it makes an installer from that, which also adds the app to the Start menu and
Windows' list of apps. CI makes one for a new app, installs it, opens the app and removes it
([test](../Tests/WindowsPackages/test.ps1)). The program is called after the app (`--app-name`) and says its version. Its icon is
the `.ico` that `--icon` names, or else is made of the images up to 256 pixels wide in the package's `AppIcon`; without either it
has TepUI's. To sign the installer, add `--sign-cert MyCertificate.pfx --sign-password <password>`; `--timestamp-url` names another
time server than DigiCert's. `signtool.exe` has to be on the PATH (`osslsigncode` elsewhere). That signs the installer, not the program
in it. If your certificate isn't a file, [sign the installer afterwards](#33-signing-with-a-cloud-service).

On Linux or a Mac both formats can be made of parts that were built on Windows: `--swift-dll <path>` names the app's library, with
Swift's runtime and the package's resources beside it, and `--host-pack <folder or zip>` a launcher of the same TepUI, as
[this script](../Packaging/windows/host-pack.ps1) builds it. [All packages in CI](#5-all-packages-in-ci) has a workflow to copy. Build the
library on Windows as well, for instance on a Windows machine of your CI: elsewhere it would need Microsoft's headers, whose terms
don't say that they allow that.

The ZIP's folder has the app's library, Swift's runtime, and TepUI's launcher with .NET and the Windows App SDK. Whoever gets it
unpacks it and starts `<app>.exe`; nothing else has to be installed.

An app with a WinUI host of its own publishes that project with `-p:WindowsPackageType=None -p:WindowsAppSDKSelfContained=true
--self-contained`, and puts the same library and runtime beside the program. Since .NET 9 an app's executable turns on hardware
shadow stacks (CET), a protection against attacks, for the whole process. Swift code pays for it as well: opening pages took 5 to
13 % more Swift time in one app. `<CETCompat>false</CETCompat>` in the app's project turns it off; weigh that against the protection.

### 3.2 MSIX Package

The Microsoft Store takes MSIX packages and signs them itself. One is made of the same folder as the ZIP, with a manifest and logos.
`MakeAppx.exe` and `SignTool.exe` are in the Windows SDK, under `C:\Program Files (x86)\Windows Kits\10\bin\<version>\x64`.

1. Make the ZIP and unpack it:

   ```powershell
   tepui package --target windows --format zip --app-name MyApp --version 1.2.3
   Expand-Archive (Get-Item dist\*.zip) dist\msix
   ```

2. Copy [Package.appxmanifest.template](../Packaging/windows/Package.appxmanifest.template) to the folder that has `MyApp.exe`, as
   `AppxManifest.xml`. Fill in the names, the publisher, the version (four numbers, of which the Store wants the last to be 0) and
   the program. For the Store, Partner Center shows the identity's name and publisher.
3. Put the logos into the folder's `Assets`: `StoreLogo.png` (50 × 50 pixels), `Square44x44Logo.png`, `Square150x150Logo.png` and
   `Wide310x150Logo.png` (310 × 150).
4. Pack it, and sign it unless it is for the Store. The certificate's subject has to be the manifest's `Publisher`:

   ```powershell
   MakeAppx.exe pack /d <that folder> /p dist\MyApp.msix /o
   SignTool.exe sign /fd SHA256 /f MyCertificate.pfx /p $env:CERT_PASSWORD dist\MyApp.msix
   ```

Windows only installs a package whose certificate it trusts, and says `0x800B0109` otherwise. Packages from the Store are trusted. To
try one of your own on your PC, make a certificate for it:

```powershell
$certificate = New-SelfSignedCertificate -Type CodeSigningCert -Subject "CN=YourOrganization" -CertStoreLocation Cert:\CurrentUser\My -NotAfter (Get-Date).AddDays(7)
Export-PfxCertificate $certificate MyCertificate.pfx -Password (ConvertTo-SecureString $env:CERT_PASSWORD -AsPlainText -Force)
Export-Certificate -Cert $certificate -FilePath MyCertificate.cer
# In a PowerShell that runs as administrator:
Import-Certificate MyCertificate.cer -CertStoreLocation Cert:\LocalMachine\TrustedPeople
```

Remove it when you are done, from `Cert:\LocalMachine\TrustedPeople` and from `My` and `CA` in `Cert:\CurrentUser`.

With Windows' developer mode on, `Add-AppxPackage -Register <that folder>\AppxManifest.xml` installs the app from the folder, without
packing or signing, to try it. An installed app can't write to its own folder.

### 3.3 Signing With a Cloud Service

Many certificates today are kept by a service and can't be had as a file. Package without `--sign-cert`, and sign what comes out with the
service's own tool. With Microsoft's Artifact Signing (formerly Trusted Signing), install
[its client tools](https://learn.microsoft.com/azure/artifact-signing/how-to-signing-integrations), and say in a file `metadata.json` what
to sign with:

```json
{
  "Endpoint": "https://<region>.codesigning.azure.net",
  "CodeSigningAccountName": "<account>",
  "CertificateProfileName": "<profile>",
  "ExcludeCredentials": ["InteractiveBrowserCredential", "ManagedIdentityCredential"]
}
```

It signs as whoever is signed in to Azure, for instance with `az login`. The last line lets it fail instead of opening a browser,
which suits scripts.

```powershell
SignTool.exe sign /fd SHA256 /tr http://timestamp.acs.microsoft.com /td SHA256 `
  /dlib <folder of the client tools>\Azure.CodeSigning.Dlib.dll /dmdf metadata.json dist\MyApp-win-x64-Setup.exe
```

An `.msix` is signed in the same way; its manifest's `Publisher` has to be the certificate's whole subject. Keep the time stamp (`/tr`):
these certificates are valid for three days, and the signature lasts longer only with it.

Like `--sign-cert`, this signs the installer alone. The installed program and `Uninstall.exe` have no signature, so Windows names no
publisher when someone removes the app. In an MSIX package the signature covers everything.

---

## 4. Android Packaging

`tepui init` makes an Android app in the package's `Android` folder; `tepui add android` adds one to an existing package. It needs Swift's SDK for Android, the Android SDK with an NDK (r27 or later), a JDK (17 or later), and once any Gradle. `tepui doctor` looks for them. Swift's SDK has to be linked with the NDK once:

```bash
tepui sdk install android
export ANDROID_NDK_HOME=<Android SDK>/ndk/<version>
bash "$(find ~/.swiftpm ~/Library/org.swift.swiftpm -name setup-android-sdk.sh 2>/dev/null | head -1)"
```

### Google Play

```bash
# Once: the upload key. Keep the file and its password safe, and out of the repository.
keytool -genkeypair -keystore upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000

read -rs TEPUI_KEYSTORE_PASSWORD && export TEPUI_KEYSTORE_PASSWORD
tepui package --target android --arch universal --format aab \
  --version 1.2.0 --build-number 12 --keystore upload.jks --key-alias upload
```

- **Build number:** Google Play takes each number once, and each has to be higher than the last. Without `--build-number` and `--version` the project's own `versionCode` and `versionName` apply.
- **Requirements:** apps target Android 16 (API 36) and run on Android 9 and later. All libraries work with 16 KB memory pages.
- **Without a key:** the file has `-unsigned` in its name, and no device installs it. To try a release build on a device, use `tepui run --target android -c release`.
- **Size:** an app bundle gives a device only the libraries for its processor. Most of the size is Foundation, and most of that is the data for languages and regions (ICU). A new app's APK for one processor is about 100 MB, as its libraries are stored so that Android can use them in place; compressed, as stores send it, it is about 37 MB.
- **Crash reports:** the bundle has the names of native functions, which Google Play uses in its reports.

An Android project that TepUI made before version 0.1.0 may need these changes:

- `gradle/wrapper/gradle-wrapper.properties`: Gradle 9.9.3 (9.6 or later).
- `app/build.gradle.kts`, `plugins`: `id("com.android.application") version "9.5.3"` and `id("org.jetbrains.kotlin.android") version "2.4.21" apply false`.
- `app/build.gradle.kts`, `android`: `compileSdk = 37`, `compileSdkMinor = 1`, `targetSdk = 36`, and no `kotlinOptions`. In its place, outside of `android`: `kotlin { compilerOptions { jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17 } }`.

### In an existing Kotlin app

1. Add TepUI's Android library to the app's `settings.gradle.kts`: `includeBuild("<TepUI>/Sources/TepAndroid/Android")`, and to the app module: `implementation("dev.tepui:tepui-android:0.1.2")`. The app needs the versions of the Android plugin, Gradle and Kotlin above.
2. Build with `tepui package --target android --project <Gradle project> --product <library>`. It puts the Swift library, the Swift runtime libraries it needs and the resources into the `app` module, then runs Gradle.
3. Start a screen that extends `TepActivity`, or show `TepComposeHost(store, bridge)` inside a screen of your own.

---

## Links that open the app

`.onOpenURL` receives links such as `myapp://item/3` once the system knows that they belong to your app:

```bash
tepui init MyApp --url-scheme myapp                   # writes it to the Android manifest
tepui add android --url-scheme myapp                  # the same, for an existing package
tepui package --target macos --product MyApp --url-scheme myapp       # Info.plist
tepui package --target linux --product MyApp --url-scheme myapp       # the .desktop file of a deb, AppImage or Flatpak
```

In an Android project that you already have, add this to the activity:

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="myapp" />
</intent-filter>
```

`TepActivity` passes the link on. An activity of your own calls `bridge.deliverOpenUrl(link)`. An AppImage has to be integrated
into the desktop, with a tool such as Gear Lever, before links reach it.

On Windows, list the schemes as `"linkSchemes": ["myapp"]` in `tepui-app.json`, or start an app of your own with
`TepWinUIApplication.RunSingleInstance`; it then also runs only once. Windows learns about the scheme from `windows.protocol`
in a package's manifest, or from your installer, which writes `Software\Classes\myapp` in the registry with the command
`"MyApp.exe" "%1"`. `tepui package --target windows --format nsis --url-scheme myapp` makes both; a ZIP has no installer, so with
`--format zip` Windows doesn't learn about the scheme.

### Files that the app opens

`.onOpenURL` also receives files that another app opens with yours, and a `DocumentGroup` shows them. The system has to know
which kinds of files those are, by their MIME types:

```bash
tepui init MyApp --opens text/plain,image/png                   # writes them to the Android manifest
tepui add android --opens text/plain,image/png                  # the same, for an existing package
tepui package --target macos --product MyApp --opens text/plain,image/png       # Info.plist
tepui package --target linux --product MyApp --opens text/plain,image/png       # the .desktop file
tepui package --target windows --opens text/plain,.page         # the installer; an extension names a kind of your own
```

`image/*` stands for every image, except on Linux. Windows goes by extensions: TepUI knows those of common kinds, and `.page` names
one itself. The app is offered under "Open with"; which one opens a file by itself stays the person's choice. An app with a host of
its own passes `opensFiles: true` to `TepWinUIApplication.RunSingleInstance`. In an Android project that you already have, add this
to the activity:

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <data android:scheme="content" android:mimeType="text/plain" />
</intent-filter>
```

On Android the app gets a copy in its cache, which stays for a day. When a `DocumentGroup` saves it, the changes go back to the other
app's file, if that app allows it. Files that belong to your own app aren't opened this way.

## 5. All packages in CI

Android, Linux and Windows packages can be made on one Linux machine. Only two things need another system: Apple's apps need a Mac,
and the Swift library of the Windows app is built on Windows. This workflow does it for a tag, for a package called `MyApp` that
`tepui init` has made.

```yaml
name: Packages
on:
  push:
    tags: ["v*"]

jobs:
  windows-library:
    runs-on: windows-2022
    steps:
      - uses: actions/checkout@v5
      - uses: compnerd/gha-setup-swift@9ff1ee4c44888c5817fc14d1b257ac8cabb4935f
        with:
          swift-version: swift-6.4.2-release
          swift-build: 6.4.2-RELEASE
      - name: Build the library, with Swift's runtime and the package's resources beside it
        shell: pwsh
        run: |
          swift build -c release --product MyAppBridge
          $built = (swift build -c release --show-bin-path).Trim()
          $runtime = Split-Path (where.exe swiftCore.dll | Select-Object -First 1)
          New-Item -ItemType Directory library
          Copy-Item "$built\MyAppBridge.dll", "$runtime\*.dll" library
          Get-ChildItem $built -Directory | Where-Object Extension -in ".resources", ".bundle" | Copy-Item -Recurse -Destination library
      - uses: actions/upload-artifact@v6
        with:
          name: windows-library
          path: library

  packages:
    needs: windows-library
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v5
      - uses: actions/download-artifact@v7
        with:
          name: windows-library
          path: library
      - uses: actions/setup-java@v5
        with:
          distribution: temurin
          java-version: "21"
      - uses: gradle/actions/setup-gradle@v5
      - name: Swift, its Android SDK, NSIS and tepui
        run: |
          sudo apt-get update && sudo apt-get install -y nsis unzip osslsigncode
          mkdir "$HOME/swift"
          curl -fsSL https://download.swift.org/swift-6.4.4-release/ubuntu2404/swift-6.4.4-RELEASE/swift-6.4.4-RELEASE-ubuntu24.04.tar.gz |
            tar -xz -C "$HOME/swift" --strip-components=1
          export PATH="$HOME/swift/usr/bin:$PATH"
          swift package resolve
          swift build --package-path .build/checkouts/TepUI --scratch-path "$HOME/tepui" --product tepui
          echo "$HOME/swift/usr/bin" >> "$GITHUB_PATH"
          echo "$HOME/tepui/debug" >> "$GITHUB_PATH"
          "$HOME/tepui/debug/tepui" sdk install android
          export ANDROID_NDK_HOME="${ANDROID_NDK_LATEST_HOME:-$ANDROID_NDK_HOME}"
          bash "$(find "$HOME/.swiftpm/swift-sdks" -name setup-android-sdk.sh | head -1)"
      - name: Package
        env:
          TEPUI_KEYSTORE_PASSWORD: ${{ secrets.KEYSTORE_PASSWORD }}
          KEYSTORE: ${{ secrets.KEYSTORE }}   # the file, as base64
        run: |
          version="${GITHUB_REF_NAME#v}"
          base64 -d <<< "$KEYSTORE" > upload.jks
          tepui package --target android --arch universal --format aab --version "$version" --build-number "$GITHUB_RUN_NUMBER" \
            --keystore upload.jks --key-alias upload --out dist
          for format in deb appimage; do
            tepui package --target linux --arch x86_64 --format $format --container swift:6.4.2-noble --product MyApp \
              --app-name MyApp --bundle-id org.example.myapp --version "$version" --out dist
          done
          tepui package --target windows --arch x86_64 --format nsis --product MyAppBridge --swift-dll library/MyAppBridge.dll \
            --app-name MyApp --version "$version" --out dist
      - uses: actions/upload-artifact@v6
        with:
          name: packages
          path: |
            dist/*.aab
            dist/*.deb
            dist/*.AppImage
            dist/*-Setup.exe
```

The launcher for Windows comes from TepUI's release of the same version; `--host-pack` names another. To sign the installer, add
`--sign-cert` and its password. TepUI's CI makes the installer of a new app in this way and opens the app on Windows
([script](../Tests/WindowsPackages/linux.sh)).
