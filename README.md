# realme-linux

**Run a full Arch Linux XFCE desktop on a rooted Realme Android phone — no PC required after setup.**

Tested on **Realme 3 (RMX1825, Helio P70)** running **Android 9 (ColorOS)** with **Magisk** root.  
Display is handled by **Termux:X11** (software rendering). The desktop boots automatically every time the phone starts.

---

Before everything here is my rooting guide - 

[Link Text](https://medium.com/@y0k1monk110/rooting-the-realme-3-rmx1825-when-xda-comes-up-empty-you-do-it-yourself-228b901c965f)

Here is the picture - 

![Screenshot of dashboard](./images/pic.jpeg)


## How it works

```
Android boot
  └─ Magisk runs service.d/99-arch-desktop.sh
       ├─ Termux wake-lock (keeps CPU awake)
       ├─ sshd (Termux, port 8022)
       ├─ mount /proc /sys /dev /dev/pts /dev/shm → chroot
       ├─ dbus-launch startxfce4 (DISPLAY=:0 inside chroot)
       └─ am start Termux:X11 → fullscreen XFCE appears
```

---

## Prerequisites

Install these on your phone before running `deploy.sh`:

| App | Source | Purpose |
|-----|--------|---------|
| **Termux** (`com.termux`) | F-Droid | Linux userspace, SSH daemon |
| **Termux:X11** (`com.termux.x11`) | F-Droid / GitHub | X11 display server |
| **Magisk** | magiskmanager.com | Root & service.d hooks |

Inside Termux, install the SSH daemon:
```sh
pkg update && pkg install openssh
```

Set up an Arch Linux ARM chroot at `/data/local/tmp/chroot` with XFCE4:
```sh
# Inside Termux — download and extract Arch Linux ARM rootfs
pkg install wget proot
cd /data/local/tmp
mkdir chroot && cd chroot
wget http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz
tar -xzf ArchLinuxARM-aarch64-latest.tar.gz
rm ArchLinuxARM-aarch64-latest.tar.gz

# Bootstrap pacman and install XFCE (run as root inside chroot)
su -c 'chroot /data/local/tmp/chroot /bin/bash -c "
    pacman-key --init && pacman-key --populate archlinuxarm
    pacman -Syu --noconfirm
    pacman -S --noconfirm xfce4 xfce4-goodies xfce4-terminal onboard dbus openssh
"'
```

---

## Repo layout

```
realme-linux/
├── deploy.sh                          # One-shot PC installer (run via ADB)
├── scripts/
│   ├── 99-arch-desktop.sh             # Magisk boot script → goes to /data/adb/service.d/
│   ├── set_xfce_wallpaper.sh          # PC helper: push + apply XFCE wallpaper
│   └── set_android_wallpaper.sh       # PC helper: push + apply Android home wallpaper
├── host/
│   ├── pc_setup_android_ui.fish       # Fish: install APKs + configure UI over ADB
│   └── pc_connect_helpers.fish        # Fish: phone_ssh / phone_view functions
├── chroot-config/
│   └── root/
│       ├── .config/autostart/
│       │   └── onboard.desktop        # Autostart on-screen keyboard in XFCE
│       └── Desktop/
│           └── xfce-termux-shell.desktop  # XFCE shortcut → Termux shell via SSH
├── .termux/
│   └── termux.properties              # 2-row extra-keys bar (ESC, CTRL, ALT, arrows…)
└── docs/
    ├── TROUBLESHOOTING.md
    └── ARCHITECTURE.md
```

---

## Quick start

### From your PC (Linux/Mac, ADB connected)

```bash
git clone https://github.com/YOUR_USERNAME/realme-linux
cd realme-linux
bash deploy.sh
```

Then manually copy `.termux/termux.properties` into Termux and run `termux-reload-settings`.  
Reboot the phone — XFCE should appear automatically.

### Manual step-by-step

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for a full breakdown of every phase.

---

## Connecting from a PC

```bash
# Forward the SSH port and open a shell
adb forward tcp:8022 tcp:8022
ssh -o StrictHostKeyChecking=no -p 8022 u0_a195@127.0.0.1

# Mirror the screen
scrcpy --stay-awake
```

Or source the fish helpers:
```fish
source host/pc_connect_helpers.fish
phone_ssh    # SSH into Termux
phone_view   # Open scrcpy
```

---

## Wallpapers

```bash
# Set XFCE desktop wallpaper
bash scripts/set_xfce_wallpaper.sh ~/Pictures/my-wallpaper.png

# Set Android launcher wallpaper
bash scripts/set_android_wallpaper.sh ~/Pictures/my-wallpaper.jpg
```

---

## Keyboard input

| Method | Where |
|--------|-------|
| **Unexpected Keyboard** (APK) | Android / Termux — Ctrl, Alt, Esc, Tab, arrows |
| **Termux extra-keys bar** | 2-row toolbar configured via `.termux/termux.properties` |
| **onboard** (pacman) | Inside XFCE — floating X11 on-screen keyboard |
| **Host PC keyboard** | Via `scrcpy` or SSH |

---

## Known issues

| Issue | Workaround |
|-------|-----------|
| `/system` writes fail with `EUCLEAN` | Never modify `/system` directly; use Magisk systemless overlays or software keyboards |
| `getevent /dev/input/event*` wildcard rejected by Toybox | Use `getevent -lq` with no path argument to monitor all devices |
| `$PATH` expands too early in nested `su -c "..."` | Explicitly set `PREFIX`, `HOME`, and `PATH` inside the subshell |
| `termux-notification` not found | Install `termux-api` package + matching Termux:API APK |
| Chromium/Firefox sluggish (software rendering, Helio P70) | Use `w3m`, `lynx`, `dillo`, or `netsurf` instead |
| Screen lock blocks X11 on boot | Clear Android PIN/pattern via Settings or `locksettings clear` before rebooting |

---

## Packages reference

**Arch chroot (pacman)**
- `xfce4` `xfce4-goodies` `xfce4-terminal` — desktop environment
- `onboard` — on-screen keyboard
- `dbus` `openssh` — session bus & SSH
- *(optional)* `dillo` `netsurf` — lightweight browsers

**Termux (pkg)**
- `openssh` — SSH daemon on port 8022
- *(optional)* `w3m` `lynx` — CLI browsers

**Android APKs**
- `fr.neamar.kiss` (F-Droid) — KISS Launcher (replaces stuck FallbackHome)
- `juloo.keyboard2` (F-Droid) — Unexpected Keyboard



