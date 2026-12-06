#!/system/bin/sh
# Magisk service.d script: /data/adb/service.d/99-arch-desktop.sh
# Waits for boot completion, acquires wake-lock, starts sshd + Arch XFCE, and launches Termux:X11.

CHROOT_DIR="/data/local/tmp/chroot"
TERMUX_PREFIX="/data/data/com.termux/files/usr"
TERMUX_HOME="/data/data/com.termux/files/home"
LOG_FILE="/data/local/tmp/99-arch-desktop.log"

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done
sleep 3

{
    echo "=== Starting Arch Desktop at $(date) ==="
    TERMUX_UID=$(stat -c "%u" "$TERMUX_HOME" 2>/dev/null)

    # Acquire Termux wake lock
    if [ -x "$TERMUX_PREFIX/bin/termux-wake-lock" ] && [ -n "$TERMUX_UID" ]; then
        su "$TERMUX_UID" -c "export PREFIX=$TERMUX_PREFIX HOME=$TERMUX_HOME PATH=$TERMUX_PREFIX/bin:\$PATH; termux-wake-lock" || true
    fi

    # Start sshd inside Termux if not already running
    if [ -x "$TERMUX_PREFIX/bin/sshd" ] && [ -n "$TERMUX_UID" ]; then
        if ! pgrep -f "$TERMUX_PREFIX/bin/sshd" >/dev/null 2>&1; then
            su "$TERMUX_UID" -c "export PREFIX=$TERMUX_PREFIX HOME=$TERMUX_HOME PATH=$TERMUX_PREFIX/bin:\$PATH; sshd" || true
        fi
    fi

    # Mount chroot pseudo-filesystems and start XFCE on :0
    if [ -d "$CHROOT_DIR/bin" ]; then
        mountpoint -q "$CHROOT_DIR/proc"    || mount -t proc proc "$CHROOT_DIR/proc"
        mountpoint -q "$CHROOT_DIR/sys"     || mount -t sysfs sys "$CHROOT_DIR/sys"
        mountpoint -q "$CHROOT_DIR/dev"     || mount -o bind /dev "$CHROOT_DIR/dev"
        mountpoint -q "$CHROOT_DIR/dev/pts" || mount -t devpts devpts "$CHROOT_DIR/dev/pts"
        mountpoint -q "$CHROOT_DIR/dev/shm" || mount -t tmpfs -o size=256M tmpfs "$CHROOT_DIR/dev/shm"

        if ! pgrep -f "xfce4-session" >/dev/null 2>&1; then
            chroot "$CHROOT_DIR" /bin/bash -c '
                export DISPLAY=:0
                export XDG_RUNTIME_DIR=/tmp/runtime-root
                mkdir -p "$XDG_RUNTIME_DIR"
                chmod 700 "$XDG_RUNTIME_DIR"
                dbus-launch --exit-with-session startxfce4 >/tmp/xfce4.log 2>&1 &
            '
        fi
    fi

    # Bring Termux:X11 to foreground
    am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity >/dev/null 2>&1 || true
    echo "=== Done ==="
} >> "$LOG_FILE" 2>&1
