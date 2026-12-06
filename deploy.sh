#!/usr/bin/env bash
# deploy.sh — Push and install everything to the phone over ADB (run from PC).
set -euo pipefail

echo "[1/5] Installing APKs..."
TMPDIR=$(mktemp -d)
curl -fsSL -o "$TMPDIR/kiss.apk"          "https://f-droid.org/repo/fr.neamar.kiss_203.apk"
curl -fsSL -o "$TMPDIR/unexpected-kb.apk" "https://f-droid.org/repo/juloo.keyboard2_31.apk"
adb install -r "$TMPDIR/kiss.apk"
adb install -r "$TMPDIR/unexpected-kb.apk"
rm -rf "$TMPDIR"

echo "[2/5] Setting default launcher and IME..."
adb shell "su -c '
    cmd package set-home-activity fr.neamar.kiss/.MainActivity || true
    ime enable juloo.keyboard2/.Keyboard2 || true
    ime set juloo.keyboard2/.Keyboard2 || true
'"

echo "[3/5] Applying immersive mode and system bar config..."
adb shell "su -c '
    settings put secure status_bar_disabled 0
    settings put global policy_control immersive.full=com.termux.x11
    wm overscan reset
'"

echo "[4/5] Pushing Magisk boot script..."
adb push scripts/99-arch-desktop.sh /sdcard/99-arch-desktop.sh
adb shell "su -c '
    mv /sdcard/99-arch-desktop.sh /data/adb/service.d/99-arch-desktop.sh
    chmod 755 /data/adb/service.d/99-arch-desktop.sh
'"

echo "[5/5] Pushing chroot config files..."
adb shell "su -c 'mkdir -p /data/local/tmp/chroot/root/.config/autostart /data/local/tmp/chroot/root/Desktop'"
adb push chroot-config/root/.config/autostart/onboard.desktop /sdcard/onboard.desktop
adb push chroot-config/root/Desktop/xfce-termux-shell.desktop /sdcard/xfce-termux-shell.desktop
adb shell "su -c '
    mv /sdcard/onboard.desktop         /data/local/tmp/chroot/root/.config/autostart/onboard.desktop
    mv /sdcard/xfce-termux-shell.desktop /data/local/tmp/chroot/root/Desktop/xfce-termux-shell.desktop
    chmod 644 /data/local/tmp/chroot/root/.config/autostart/onboard.desktop
    chmod 644 /data/local/tmp/chroot/root/Desktop/xfce-termux-shell.desktop
'"

echo ""
echo "Done! Configure Termux's extra-keys by copying .termux/termux.properties to"
echo "  /data/data/com.termux/files/home/.termux/termux.properties"
echo "then run: termux-reload-settings"
echo ""
echo "Reboot the phone to trigger the Magisk boot script."
