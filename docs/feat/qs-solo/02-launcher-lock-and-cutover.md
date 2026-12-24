# Part 2: Launcher, Lockscreen and Removing Caelestia

**Result:** the new shell is the session shell and caelestia is gone from the flake. Caelestia is removed only after the lockscreen passes every check below.

Previous: [Part 1](01-foundation-and-sidebar.md). Next: [Part 3](03-dashboard-and-panels.md).

## Steps

### 1. Wallpaper
- The shell draws the wallpaper on every monitor with a short crossfade.
- Images come from `modules/themes/wallpapers-ca`. The choice is saved in `~/.local/state/qs-solo/`, with `forest-city.png` as the fallback.
- Images only: `cyvid.mp4` is skipped.

### 2. Launcher
- Opens centred on the focused monitor and closes on Escape or clicking away.
- App search with fuzzy matching; frequently used apps rank higher. Terminal apps open in kitty.
- A second mode shows wallpaper thumbnails: arrows to browse, Enter to apply.
- No calculator, actions or other macros.
- `SUPER+A` moves to it at cutover. Rofi keeps `SUPER+SPACE`, emoji, games, music and clipboard for now.

### 3. Lockscreen
- Login and time in the middle, system fetch on one side, now playing on the other. The background is the blurred wallpaper.
- The notifications panel is added in Part 3, once the shell receives notifications itself.
- Uses the Wayland session lock (`WlSessionLock`), so the compositor hides the desktop even if the shell crashes.
- Passwords are checked through a dedicated `security.pam.services.qs-solo` entry.
- Locking is available over IPC. **Unlocking is not**, so no script can bypass the password.
- If the shell crashes while locked, systemd restarts it and it locks again. This needs `misc.allow_session_lock_restore` in `settings.lua`.

### 4. Idle and sleep
- Point hypridle's `lock_cmd` at the new lock and remove `unlock_cmd`. Both currently call `hyprlock`, which isn't installed.
- Set hypridle to hold off sleep until the screen is locked.
- Caelestia also runs its own idle timers. Record what they do before removal and move the wanted ones (screen off, suspend) into hypridle, where those listeners are commented out.

### 5. Cutover
Do this in one commit, only after the lockscreen checks pass:

- Start `qs-solo` with the session.
- Point `SUPER+A` and `SUPER+ALT+L` at the new shell, and update `keybinds.sh`.
- Enable the existing `swaync` module as the default notification service until Part 3. `SUPER+SHIFT+N` already calls it.
- Remove the `caelestia-shell` flake input, its Home Manager import, the CLI override and `programs.caelestia`. Refresh with `nix flake lock`, so nothing else is updated.
- Remove the waybar import and its `CTRL+ESCAPE` bind.
- Remove the caelestia entries from the glance release list.

Volume and brightness keys keep working, without an on-screen display until Part 3.

## Checks

**Lockscreen, all required before cutover.** Keep a second TTY logged in while testing.

- [ ] Correct password unlocks; wrong and empty passwords don't
- [ ] `SUPER+ALT+L`, `loginctl lock-session` and the 5 minute idle timer all lock
- [ ] Suspend and lid close: the lock is already showing on wake, with no flash of the desktop
- [ ] Killing the shell while locked keeps the session locked, and the restarted lock accepts the password
- [ ] Saving a QML file while locked doesn't unlock
- [ ] Every monitor is covered, including one plugged in while locked

Before cutover, caelestia also reacts to `loginctl lock-session`, so stop it for these tests and test with a temporary build (`nixos-rebuild test`).

**After cutover**

- [ ] `grep -ri caelestia` finds only docs and comments
- [ ] Launcher opens apps and changes wallpaper; the wallpaper survives a reboot
- [ ] Test notification appears (`notify-send test`)
- [ ] Toplevel build is quicker with no caelestia packages to compile

**Rollback:** choose the previous generation at boot, or revert the cutover commit.

## Please confirm

- Idle behaviour: lock at 5 minutes, screen off at 6, suspend at 10. These are the values already commented out in the hypridle module.
