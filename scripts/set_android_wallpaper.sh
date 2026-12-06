#!/usr/bin/env bash
# Push an image from PC and set it as Android home screen wallpaper via root.
set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 /path/to/wallpaper.jpg"
    exit 1
fi

IMG_PATH="$1"
if [ ! -f "$IMG_PATH" ]; then
    echo "Error: file not found: $IMG_PATH"
    exit 1
fi

adb push "$IMG_PATH" /sdcard/wallpaper_tmp.jpg
adb shell "su -c '
    cp /sdcard/wallpaper_tmp.jpg /data/system/users/0/wallpaper
    chown system:system /data/system/users/0/wallpaper
    chmod 600 /data/system/users/0/wallpaper
    rm -f /sdcard/wallpaper_tmp.jpg
    killall com.android.systemui || true
'"
echo "Updated Android wallpaper and refreshed SystemUI."
