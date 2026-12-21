#!/bin/bash
set -eu
cd "$(dirname "$0")"
app=build/DeskPet.app
root="$app/Contents"
mkdir -p "$root/MacOS" "$root/Resources/Assets/giant"
swiftc -O -module-cache-path "$PWD/build/cache" Sources/*.swift -o "$root/MacOS/DeskPet"
rsync -a --delete --include=2nd.mp4 --exclude='*' --delete-excluded Assets/giant/ "$root/Resources/Assets/giant/"
python3 Tools/prepare.py "$root/Resources/Assets/small"
swiftc -O -module-cache-path build/cache Sources/Clips.swift Tools/Poses.swift -o build/poses
build/poses "$root/Resources/Assets/small"
swift -module-cache-path build/cache Tools/AppIcon.swift
iconutil -c icns build/DeskPet.iconset -o "$root/Resources/DeskPet.icns"
cp Info.plist "$root/"
codesign --force -s - "$app"
