# Makes a new app and its installer, installs it, opens it without Swift on the PATH, and removes it again. Opens it as an MSIX
# package too, made of the same folder as docs/Packaging.md says, without packing and signing.
# Needs Swift, the .NET SDK and NSIS, and the rights of an administrator.
#
#   Tests/WindowsPackages/test.ps1 <empty folder with a short path>
#   Tests/WindowsPackages/test.ps1 <the folder> <Setup.exe>    # only installs what was made elsewhere, as by linux.sh
#
# The first also leaves what linux.sh makes an installer of in the folder "parts": the app without its launcher, and the launcher.
param([Parameter(Mandatory)][string]$Work, [string]$Setup)
$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true
$repo = (Resolve-Path "$PSScriptRoot/../..").Path
$name = "Packaged App"
New-Item -ItemType Directory -Force $Work | Out-Null
$env:PATH += ";${env:ProgramFiles(x86)}\NSIS"

if (-not $Setup) {
Push-Location $repo
swift build --product tepui --scratch-path "$Work\tool"
$tools = (swift build --scratch-path "$Work\tool" --show-bin-path).Trim()
$tepui = "$tools\tepui.exe"
& $tepui init $name --dir "$Work\app" --tepui-path $repo
Pop-Location
Push-Location "$Work\app"
# An icon of 32 x 32 red pixels, as a catalog has it.
$set = New-Item -ItemType Directory -Force "Assets.xcassets\AppIcon.appiconset"
Add-Type -AssemblyName System.Drawing
$red = [Drawing.Bitmap]::new(32, 32)
[Drawing.Graphics]::FromImage($red).Clear([Drawing.Color]::Red)
$red.Save("$set\icon_32.png")
# A certificate that nobody trusts, for a day: enough to see that the installer is signed with it.
$own = New-SelfSignedCertificate -Type CodeSigningCert -Subject "CN=TepUI Test" -CertStoreLocation Cert:\CurrentUser\My -NotAfter (Get-Date).AddDays(1)
Export-PfxCertificate $own "$Work\own.pfx" -Password (ConvertTo-SecureString "packaged" -AsPlainText -Force) | Out-Null
foreach ($store in "My", "CA") { Remove-Item "Cert:\CurrentUser\$store\$($own.Thumbprint)" -ErrorAction Ignore }
$signtool = Get-Item "${env:ProgramFiles(x86)}\Windows Kits\10\bin\10.*\x64\signtool.exe" | Sort-Object FullName | Select-Object -Last 1
$env:PATH += ";$($signtool.DirectoryName)"
& $tepui package --target windows --format nsis --app-name $name --version 1.2.3 --url-scheme packagedapp --opens text/plain,.packaged `
    --sign-cert "$Work\own.pfx" --sign-password packaged
Remove-Item "$Work\own.pfx"
$Setup = (Get-Item "dist\*-Setup.exe").FullName
$signature = Get-AuthenticodeSignature $Setup
if ($signature.SignerCertificate.Thumbprint -ne $own.Thumbprint -or -not $signature.TimeStamperCertificate) { throw "the installer isn't signed: $($signature.StatusMessage)" }
"ok    the installer is signed, with the time"

$library = "PackagedAppBridge"
# What tepui package has built.
$built = (swift build -c release --scratch-path "dist\.tepui-scratch\windows-win-x64" --show-bin-path).Trim()
$runtime = Split-Path (where.exe swiftCore.dll | Select-Object -First 1)
$parts = New-Item -ItemType Directory -Force "$Work\parts\library"
Copy-Item "$built\$library.dll", "$runtime\*.dll" $parts
Get-ChildItem $built -Directory | Where-Object Extension -in ".resources", ".bundle" | Copy-Item -Recurse -Destination $parts
Pop-Location
$version = (& $tepui --version) -replace "[^0-9.]"
& "$repo\Packaging\windows\host-pack.ps1" x64 $version "$Work\parts\host.zip"
}
$installer = Get-Item $Setup
"ok    the installer has $([math]::Round($installer.Length / 1MB)) MB"

Start-Process $installer.FullName -ArgumentList "/S" -Wait
$key = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$name"
$entry = Get-ItemProperty $key
if ($entry.DisplayVersion -ne "1.2.3") { throw "the installed version is $($entry.DisplayVersion)" }
$folder = $entry.InstallLocation
"ok    it is installed in $folder"

$exe = Get-Item $entry.DisplayIcon
if ($exe.Name -ne "$name.exe") { throw "the program is called $($exe.Name)" }
$about = $exe.VersionInfo
if ($about.FileDescription -ne $name -or $about.ProductVersion -ne "1.2.3") { throw "the program says it is $($about.FileDescription) $($about.ProductVersion)" }
Add-Type -AssemblyName System.Drawing
$icon = [Drawing.Icon]::ExtractAssociatedIcon($exe.FullName).ToBitmap()
if ($icon.GetPixel(16, 16).ToArgb() -ne [Drawing.Color]::Red.ToArgb()) { throw "the program has another icon: $($icon.GetPixel(16, 16))" }
foreach ($unused in "onnxruntime.dll", "DirectML.dll") { if (Test-Path "$folder\$unused") { throw "$unused is in it, which nothing uses" } }
"ok    the program has the app's name, version and icon"

# What the app needs has to be in its folder or in Windows.
$path = $env:PATH
$env:PATH = "$env:SystemRoot\System32;$env:SystemRoot"
$app = Start-Process $entry.DisplayIcon -PassThru
$env:PATH = $path
for ($i = 0; $i -lt 60 -and -not $app.HasExited -and $app.MainWindowHandle -eq 0; $i++) { Start-Sleep 1; $app.Refresh() }
if ($app.HasExited) { throw "the app ended with $($app.ExitCode)" }
if ($app.MainWindowHandle -eq 0) { throw "the app shows no window" }
Start-Sleep 3
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
$screen = [Windows.Forms.Screen]::PrimaryScreen.Bounds
$picture = [Drawing.Bitmap]::new($screen.Width, $screen.Height)
[Drawing.Graphics]::FromImage($picture).CopyFromScreen(0, 0, 0, 0, $picture.Size)
$picture.Save("$Work\installed.png")
$app.Refresh()
$title = $app.MainWindowTitle
$outside = $app.Modules.FileName | Where-Object { -not $_.StartsWith($folder, "OrdinalIgnoreCase") -and -not $_.StartsWith($env:SystemRoot, "OrdinalIgnoreCase") }
if ($outside) { throw "it uses libraries from elsewhere: $outside" }
$app.CloseMainWindow() | Out-Null
if (-not $app.WaitForExit(30000)) { $app.Kill(); throw "the app doesn't end when its window is closed" }
"ok    it opens '$title' and ends with its window"

# Windows starts it for its links. A file that is opened then goes to the copy that runs.
$classes = "HKLM:\Software\Classes"
foreach ($suffix in "txt", "packaged") {
    if ((Get-Item "$classes\.$suffix\OpenWithProgids").GetValueNames() -notcontains "PackagedApp.File") { throw "it isn't offered for .$suffix files" }
}
$exe = Split-Path $entry.DisplayIcon -Leaf
$own = { Get-Process ([IO.Path]::GetFileNameWithoutExtension($exe)) -ErrorAction Ignore | Where-Object Path -eq $entry.DisplayIcon }
Start-Process "packagedapp://page"
for ($i = 0; $i -lt 60 -and -not (& $own | Where-Object MainWindowHandle -ne 0); $i++) { Start-Sleep 1 }
$running = & $own
if (@($running).Count -ne 1 -or $running.MainWindowHandle -eq 0) { throw "a link doesn't open it" }
$page = "$Work\My page.packaged"
Set-Content $page "Words"
$command = (Get-Item "$classes\PackagedApp.File\shell\open\command").GetValue("")
if ($command -ne "`"$($entry.DisplayIcon)`" `"%1`"") { throw "files are opened with $command" }
$second = Start-Process $entry.DisplayIcon -ArgumentList "`"$page`"" -PassThru
if (-not $second.WaitForExit(30000)) { $second.Kill(); throw "a file starts a second copy" }
if ($running.HasExited) { throw "a file ends the copy that runs" }
$running.CloseMainWindow() | Out-Null
if (-not $running.WaitForExit(30000)) { $running.Kill(); throw "the app doesn't end after a link and a file" }
"ok    Windows opens it for links and offers it for files"

# As an MSIX package Windows starts it differently, and it looks for its resources elsewhere.
Import-Module Appx -UseWindowsPowerShell -WarningAction Ignore
$msix = "$Work\msix"
Copy-Item $folder $msix -Recurse
Remove-Item "$msix\Uninstall.exe"
$manifest = (Get-Content "$repo\Packaging\windows\Package.appxmanifest.template" -Raw).Replace("MyApp.exe", "$name.exe")
Set-Content "$msix\AppxManifest.xml" $manifest
New-Item -ItemType Directory -Force "$msix\Assets" | Out-Null
foreach ($logo in @("StoreLogo", 50, 50), @("Square44x44Logo", 44, 44), @("Square150x150Logo", 150, 150), @("Wide310x150Logo", 310, 150)) {
    [Drawing.Bitmap]::new($logo[1], $logo[2]).Save("$msix\Assets\$($logo[0]).png")
}
$developer = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock"
if (-not (Test-Path $developer)) { New-Item $developer | Out-Null }
$before = (Get-ItemProperty $developer).AllowDevelopmentWithoutDevLicense
Set-ItemProperty $developer AllowDevelopmentWithoutDevLicense 1
try {
Add-AppxPackage -Register "$msix\AppxManifest.xml"
$package = Get-AppxPackage dev.tepui.demo
Start-Process "shell:AppsFolder\$($package.PackageFamilyName)!App"
$own = { Get-Process $name -ErrorAction Ignore | Where-Object Path -eq "$msix\$name.exe" }
for ($i = 0; $i -lt 60 -and -not (& $own | Where-Object MainWindowHandle -ne 0); $i++) { Start-Sleep 1 }
$running = & $own | Where-Object MainWindowHandle -ne 0
if (-not $running) { throw "the MSIX package shows no window" }
Start-Sleep 3
if ($running.HasExited) { throw "the app of the MSIX package ended with $($running.ExitCode)" }
$running.CloseMainWindow() | Out-Null
if (-not $running.WaitForExit(30000)) { $running.Kill(); throw "the app of the MSIX package doesn't end with its window" }
} finally {
    $package = Get-AppxPackage dev.tepui.demo
    if ($package) { Remove-AppxPackage $package.PackageFullName }
    if ($null -eq $before) { Remove-ItemProperty $developer AllowDevelopmentWithoutDevLicense }
    else { Set-ItemProperty $developer AllowDevelopmentWithoutDevLicense $before }
}
if (Get-AppxPackage dev.tepui.demo) { throw "the MSIX package is left after it was removed" }
"ok    it opens as an MSIX package, and that is removed"

# The uninstaller goes on in a copy of itself, so waiting for it isn't enough.
Start-Process "$folder\Uninstall.exe" -ArgumentList "/S" -Wait
for ($i = 0; $i -lt 30 -and (Test-Path $folder); $i++) { Start-Sleep 1 }
if ((Test-Path $folder) -or (Test-Path $key)) { throw "something is left after it was removed" }
foreach ($left in "$classes\packagedapp", "$classes\PackagedApp.File", "$classes\.packaged", "HKLM:\Software\$name") {
    if (Test-Path $left) { throw "$left is left after it was removed" }
}
if (-not (Test-Path "$classes\.txt")) { throw "it took Windows' own .txt along" }
"ok    it is removed"
