#!/bin/bash
# Packages a new app as a Flatpak, installs it for this user, and opens it: it gets GTK from GNOME's runtime, and sees
# nothing of this machine's. Needs Linux with Swift, GTK, libadwaita, flatpak, flatpak-builder, elfutils, dbus and xvfb.
#
#   Tests/LinuxPackages/flatpak.sh <x86_64|arm64> <empty folder>
set -euo pipefail
arch=$1
mkdir -p "$2"
work=$(cd "$2" && pwd)
repo=$(cd "$(dirname "$0")/../.." && pwd)
id=org.example.packaged

flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
cd "$repo"
swift build --product tepui
tepui=$(swift build --show-bin-path)/tepui
"$tepui" init "Packaged App" --dir "$work/app" --tepui-path "$repo"
cd "$work/app"
"$tepui" package --target linux --arch "$arch" --format flatpak -c release \
    --product PackagedApp --app-name PackagedApp --bundle-id $id --version 1.2.3 --out "$work/dist"
ls -l "$work"/dist/*.flatpak

# The single file is what somebody gets.
flatpak install --user -y --noninteractive "$work"/dist/*.flatpak
flatpak info --user $id | tee "$work/info.txt"
grep -q "Version: 1.2.3" "$work/info.txt"
mkdir -p "$work/packages"
timeout 120 dbus-run-session -- xvfb-run -a flatpak run --user --filesystem="$work/packages" --env=GSK_RENDERER=cairo \
    --env=TEPUI_AUTO_EXIT_MS=3000 --env=TEPUI_AUTO_SCREENSHOT_PATH="$work/packages/flatpak.png" $id 2>&1 | tee "$work/log.txt"
! grep -E "Failed to load icon|error while loading" "$work/log.txt"
test -s "$work/packages/flatpak.png"
echo "ok    the Flatpak opens a window"
