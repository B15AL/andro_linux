#!/usr/bin/env fish
# host/pc_setup_android_ui.fish
# Run from your PC to install KISS Launcher + Unexpected Keyboard over ADB,
# set them as defaults, and configure immersive mode for Termux:X11.

set tmpdir (mktemp -d)
curl -fsSL -o "$tmpdir/kiss.apk" "https://f-droid.org/repo/fr.neamar.kiss_203.apk"
curl -fsSL -o "$tmpdir/unexpected-kb.apk" "https://f-droid.org/repo/juloo.keyboard2_31.apk"

adb install -r "$tmpdir/kiss.apk"
adb install -r "$tmpdir/unexpected-kb.apk"

adb shell "su -c '
    cmd package set-home-activity fr.neamar.kiss/.MainActivity || true
    ime enable juloo.keyboard2/.Keyboard2 || true
    ime set juloo.keyboard2/.Keyboard2 || true
    settings put secure status_bar_disabled 0
    settings put global policy_control immersive.full=com.termux.x11
    wm overscan reset
'"
rm -rf "$tmpdir"
echo "Android UI configured."
