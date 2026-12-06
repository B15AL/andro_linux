#!/usr/bin/env bash
# Push an image from PC to Arch chroot and apply it to XFCE desktop.
set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 /path/to/wallpaper.png [chroot_dir]"
    exit 1
fi

IMG_PATH="$1"
CHROOT_DIR="${2:-/data/local/tmp/chroot}"

if [ ! -f "$IMG_PATH" ]; then
    echo "Error: file not found: $IMG_PATH"
    exit 1
fi

adb push "$IMG_PATH" /sdcard/wallpaper_tmp
adb shell "su -c '
    mkdir -p \"$CHROOT_DIR/root\"
    mv /sdcard/wallpaper_tmp \"$CHROOT_DIR/root/wallpaper.png\"
    chmod 644 \"$CHROOT_DIR/root/wallpaper.png\"
    chroot \"$CHROOT_DIR\" /bin/bash -c \"
        export DISPLAY=:0
        XFCE_PID=\\\$(pgrep -n xfce4-session || true)
        if [ -n \\\"\\\$XFCE_PID\\\" ] && [ -r \\\"/proc/\\\$XFCE_PID/environ\\\" ]; then
            DBUS_ADDR=\\\$(tr \\\"\\\\0\\\" \\\"\\\\n\\\" < \\\"/proc/\\\$XFCE_PID/environ\\\" | grep ^DBUS_SESSION_BUS_ADDRESS= | cut -d= -f2- || true)
            [ -n \\\"\\\$DBUS_ADDR\\\" ] && export DBUS_SESSION_BUS_ADDRESS=\\\"\\\$DBUS_ADDR\\\"
        fi
        PROPS=\\\$(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep last-image || true)
        if [ -n \\\"\\\$PROPS\\\" ]; then
            for p in \\\$PROPS; do
                xfconf-query -c xfce4-desktop -p \\\"\\\$p\\\" -s /root/wallpaper.png
            done
        else
            xfconf-query -c xfce4-desktop -p /backdrop/screen0/monitorscreen/workspace0/last-image -n -t string -s /root/wallpaper.png || true
        fi
        xfdesktop --reload >/dev/null 2>&1 || true
    \"
'"
echo "Applied wallpaper to XFCE: /root/wallpaper.png"
