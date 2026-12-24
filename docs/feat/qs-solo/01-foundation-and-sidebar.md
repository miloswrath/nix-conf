# Part 1: Foundation and Sidebar

**Result:** a new Quickshell config with a working left sidebar that hot-reloads from this repo. Caelestia stays installed and remains the default session shell.

Next: [Part 2](02-launcher-lock-and-cutover.md), [Part 3](03-dashboard-and-panels.md). Requirements: [qs-solo.md](../qs-solo.md).

## Rules for all three parts

- Pure QML, written from scratch, on nixpkgs `quickshell` (0.3.2). No C++ plugin. Caelestia is a behaviour reference only; its code is GPL-3 and this repo is public.
- Catppuccin Mocha with the mauve accent. Colours, sizes and durations come from `Theme.qml`, never inline.
- Full pill for the sidebar and the workspace pills inside it. Everything else uses one 10px radius, matching Hyprland's `rounding`.
- Slides and fades of 110-150ms with an ease-out curve. No bounce, overshoot or morphing.
- One logical change per commit.

## Layout

```
modules/desktop/hyprland/programs/quickshell/
  default.nix        package, service, live/packaged switch
  shell/
    shell.qml        entry point
    config/          Theme.qml, AppIcons.qml
    services/        singletons that hold data (no UI)
    components/      shared UI: Popout, IconButton, Slider, Card
    modules/         bar/ now; launcher/, lock/, dashboard/ etc. later
```

## Steps

### 1. Clean starting point
- Commit the existing monitor, audio, hypridle and `flake.lock` changes separately from this work.

### 2. Nix module
- Add the module above and import it from `modules/desktop/hyprland/default.nix`.
- Link `shell/` to `~/.config/quickshell/solo` with `mkOutOfStoreSymlink`, so saving a QML file reloads the shell without a rebuild.
- Add a `live` switch: `true` uses the repo symlink, `false` uses a copy in the Nix store. It stays `true` until the end of Part 3.
- Add a `qs-solo` user service, **not started automatically** in this part.
- New files must be `git add`ed before a rebuild, because flakes ignore untracked files.

### 3. Theme and shared components
- `Theme.qml`: Mocha palette, radius, spacing, font (JetBrains Mono Nerd Font), durations.
- `Popout`: the single component behind every sidebar popout, so they all look and move the same.

### 4. Sidebar
- One per monitor, on the left, floating as a pill with a gap around it. It reserves its own space so windows don't sit underneath.
- Top to bottom: workspaces, flexible gap, tray, keep-alive, wifi, bluetooth, battery, clock.
- Monitors are added and removed live, including lid close.

### 5. Workspaces
- Each monitor lists only the workspaces Hyprland reports on it, so `monitors.lua` stays the only place the split is defined.
- Each pill shows its number and the icons of its open apps, with a cap and `+n` when there are many. The active one is mauve.
- Shows occupied workspaces plus the active one. Click to switch, scroll to cycle.
- `AppIcons.qml` maps window class to a custom icon and falls back to the app's own icon.

### 6. Status icons and popouts
Icons are always visible. Hovering opens a popout beside the bar; clicking pins it open.

| Icon | Popout | Source |
|---|---|---|
| Wifi | on/off, network list, connect with password, disconnect | `Quickshell.Networking` |
| Bluetooth | on/off, paired devices, connect, scan | `Quickshell.Bluetooth` |
| Battery | percentage, time left, power profile | `Quickshell.Services.UPower` |

- Networks needing more than a password (such as university or work logins) open `nm-connection-editor`.
- **Keep-alive button:** a toggle that stops the laptop locking, blanking or suspending from inactivity. Mauve while on, always off after a restart. Manual lock and lid close still work.
- Tray icons collapse behind one button and expand on hover, with their normal menus.
- `nm-applet` keeps running: it handles the VPN password prompts.

## Checks

Stop caelestia (`systemctl --user stop caelestia`) and start `qs-solo` to test, then swap back. While caelestia is stopped the laptop **will not lock**.

- [x] `nix flake check` and the toplevel build pass
- [x] Saving a QML file updates the running shell
- [ ] Windows never sit under the bar; workspaces switch by click and scroll
- [ ] Wifi connects to a known and a new network; bluetooth connects; power profile changes
- [ ] Keep-alive on: the idle lock does not fire; off: it does
- [ ] Tray expands, collapses and opens menus
- [ ] With an external monitor: each bar shows only its own workspaces, including after unplugging and closing the lid
- [ ] No QML warnings in `journalctl --user -u qs-solo`

## Decided

- Empty workspaces are hidden.
