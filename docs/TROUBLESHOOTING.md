# Troubleshooting

## Desktop doesn't appear after reboot

1. Check the boot log:
   ```sh
   adb shell "su -c 'cat /data/local/tmp/99-arch-desktop.log'"
   ```
2. Verify the service script exists and is executable:
   ```sh
   adb shell "su -c 'ls -la /data/adb/service.d/99-arch-desktop.sh'"
   ```
3. Make sure Termux:X11 is installed and has been opened at least once manually before rebooting.

## "Phone is starting..." stuck screen

Install KISS Launcher and set it as the default HOME activity — see Phase B in `ARCHITECTURE.md`.

## Chroot mounts fail

If `/data/local/tmp/chroot` doesn't have a `/bin` directory, the boot script skips mounting. Make sure your Arch rootfs is fully extracted at that path.

## Termux:X11 shows black screen

- Open Termux:X11 manually and check its in-app settings — set display to `:0` if needed.
- Make sure `startxfce4` actually started: `adb shell "su -c 'pgrep -a xfce4-session'"`.

## SSH connection refused (port 8022)

```sh
adb forward tcp:8022 tcp:8022
adb shell "su -c 'pgrep -a sshd'"
```
If sshd is not running, start it manually in Termux: `sshd`.

## onboard doesn't appear in XFCE

The autostart `.desktop` file must be in `/data/local/tmp/chroot/root/.config/autostart/`.  
You can also launch it manually: `DISPLAY=:0 onboard &` inside the chroot.

## `$PATH` / environment errors in boot script

Always set `PREFIX`, `HOME`, and `PATH` explicitly when switching UIDs with `su "$UID" -c "..."`. Shell variable expansion happens in the outer (root) shell, not the target UID's shell.
