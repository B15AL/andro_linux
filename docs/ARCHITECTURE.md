# Architecture & Setup Phases

A full record of every phase from the original setup session.

---

## Phase A: Hardware Key Shortcut (Attempted & Reverted)

Tried remapping Volume Up as a desktop launch trigger via `/system/usr/keylayout/Generic.kl` and a `getevent` listener. **Both failed:**

- `mount -o rw,remount /system` + `sed -i` → `EUCLEAN: Structure needs cleaning`
- `getevent -lq /dev/input/event*` → Toybox rejects wildcard device arguments on Android 9

**Fully rolled back.** Hardware key approach abandoned in favor of software keyboards.

Rollback commands (for reference):
```sh
pkill -9 -f "getevent -lq" 2>/dev/null
pkill -9 -f "98-termux-hwkey.sh" 2>/dev/null
rm -f /data/adb/service.d/98-termux-hwkey.sh /data/local/tmp/hwkey_launch.log
rm -rf /data/adb/modules/termux_hwkey
```

---

## Phase B: Fix FallbackHome ("Phone is starting...")

ColorOS on Android 9 shows a stuck "Phone is starting..." screen (FallbackHome activity) if no launcher is set. Fix: install KISS Launcher as default HOME + Unexpected Keyboard as IME.

```bash
# From PC
curl -L -o /tmp/kiss.apk "https://f-droid.org/repo/fr.neamar.kiss_203.apk"
curl -L -o /tmp/unexpected-kb.apk "https://f-droid.org/repo/juloo.keyboard2_31.apk"
adb install -r /tmp/kiss.apk
adb install -r /tmp/unexpected-kb.apk

adb shell "su -c '
    cmd package set-home-activity fr.neamar.kiss/.MainActivity
    ime enable juloo.keyboard2/.Keyboard2
    ime set juloo.keyboard2/.Keyboard2
'"
```

---

## Phase C: Termux Extra-Keys & onboard

Configure Termux's extra-keys toolbar (2 rows, ESC through PGDN) and install `onboard` inside the Arch chroot for X11 input.

```sh
# In Termux
mkdir -p ~/.termux
# copy .termux/termux.properties from this repo, then:
termux-reload-settings

# Install onboard in chroot
su -c 'chroot /data/local/tmp/chroot /bin/bash -c "pacman -Sy --noconfirm onboard"'
# autostart desktop file is in chroot-config/root/.config/autostart/onboard.desktop
```

---

## Phase D: Per-App Immersive Mode

Hides Android status and navigation bars **only** when Termux:X11 is focused.

```sh
adb shell "su -c '
    settings put secure status_bar_disabled 0
    settings put global policy_control immersive.full=com.termux.x11
    wm overscan reset
'"
# To revert: su -c 'settings put global policy_control null'
```

---

## Phase E: Magisk Boot Script

`scripts/99-arch-desktop.sh` is deployed to `/data/adb/service.d/` so Magisk runs it on every boot.

```bash
adb push scripts/99-arch-desktop.sh /sdcard/99-arch-desktop.sh
adb shell "su -c '
    mv /sdcard/99-arch-desktop.sh /data/adb/service.d/99-arch-desktop.sh
    chmod 755 /data/adb/service.d/99-arch-desktop.sh
'"
```

Boot sequence inside the script:
1. Poll `getprop sys.boot_completed` every 2 s, then wait 3 s more
2. Resolve Termux UID → acquire wake-lock → start `sshd`
3. Idempotently mount `/proc`, `/sys`, `/dev`, `/dev/pts`, `/dev/shm` into chroot
4. `dbus-launch --exit-with-session startxfce4` (DISPLAY=:0, XDG_RUNTIME_DIR=/tmp/runtime-root)
5. `am start com.termux.x11/.MainActivity` → fullscreen X11 appears

---

## Phase F: Wallpapers

See `scripts/set_xfce_wallpaper.sh` and `scripts/set_android_wallpaper.sh`.

XFCE wallpaper is applied via `xfconf-query` + `xfdesktop --reload` with the D-Bus address extracted from the running `xfce4-session` process environment.

Android wallpaper is written directly to `/data/system/users/0/wallpaper` (root required), then SystemUI is restarted with `killall com.android.systemui`.
