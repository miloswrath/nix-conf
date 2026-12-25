# Part 3: Dashboard, Notifications and Docker

**Result:** the remaining features from the requirements are in place and the shell is packaged into the Nix store.

Previous: [Part 2](02-launcher-lock-and-cutover.md). Each step can ship on its own.

## Steps

### 1. Notification center
- Popups for new notifications, plus a dedicated panel with history grouped by app, actions, clear all and do not disturb.
- Point `SUPER+SHIFT+N` at the panel and drop the duplicate `SUPER+SHIFT+Q` bind.
- Add the notifications panel to the lockscreen, showing app name and count, with message text hidden.

### 2. Audio and brightness slider
- Slides out from the right edge on hover: output volume, microphone, brightness.
- Shows briefly when the volume or brightness keys are pressed.
- Laptop screen brightness only. External monitors would need DDC support and are left out.

### 3. Dashboard
- Opens when the pointer rests at the top centre edge, with a short delay to avoid accidental opens. Disabled over fullscreen windows.
- Data refreshes only while it is open.

| Tab | Contents |
|---|---|
| Home | time, month calendar, now playing, resource summary |
| Media | cover, controls, seek, player picker, synced lyrics |
| Performance | CPU, memory, storage, network, battery, temperatures, **Open btop** button |
| Feed | container health, Hacker News front page |

- No profile picture or weather.
- Lyrics come from LRCLIB, which receives the artist and track name. Results are cached locally.
- Hacker News uses its JSON API rather than RSS, which also gives scores and comment counts. Refreshes at most every 15 minutes and clicking opens the browser.

### 4. Docker
New module: `modules/programs/misc/docker`, replacing the commented-out block in the host config.

- Docker does not start at boot. It starts the first time you use a `docker` command.
- `autostartContainers = [];` is the allowlist, by container name. When it isn't empty, Docker starts at boot and starts those containers.
- Turning off boot start isn't enough, because containers set to `restart: always` or `unless-stopped` return whenever Docker starts. To stop that, a small script resets the restart policy and stops any container not on the allowlist. It runs:
  - before Docker shuts down, so nothing is left to return next time
  - after Docker starts, to catch what a crash or power loss left behind. In that case a container may run for a moment before it is stopped.
- Ports are published on `127.0.0.1` by default, because Docker's own firewall rules bypass the NixOS firewall. A container can still ask for another address explicitly.
- `zak` is already in the `docker` group, which is effectively root access once Docker is installed.

### 5. Container health card
- Lists name, state, health and uptime, with start, stop and logs buttons.
- Checks whether Docker is running before asking it anything, so opening the dashboard never starts it. Shows "Docker is off" with a start button instead.

### 6. Package the shell
- **Not done yet**, so problems found in testing can be fixed with hot-reload.
- Set `live = false` so the session runs the Nix store copy, and rebuild.
- Set it back to `true` whenever you want hot-reload editing again.

## Checks

- [ ] Notifications: popup, history, actions and do not disturb work; lockscreen hides message text
- [ ] Slider follows the real volume and brightness, including changes made elsewhere
- [ ] Dashboard doesn't open by accident or over fullscreen, and uses almost no CPU when closed
- [ ] Lyrics follow the song and fail quietly when offline or not found
- [ ] After a reboot, Docker is off; opening the dashboard leaves it off
- [x] A `restart: always` container that isn't allowlisted stays stopped after a reboot and the next `docker ps`
- [x] An allowlisted container starts after a reboot
- [ ] The packaged shell passes the Part 2 lockscreen checks again

## Later features

- **Google Calendar:** prepared, see [Part 4](04-google-calendar.md).
- **Replacing rofi and wlogout:** emoji, games, music, clipboard and power menu.

## Decided

- Calendar tasks are Markdown, one note per day in `~/notes/calendar`, instead of `.ics` files. `- [ ]` lines are the tasks. The editor is a window of the shell itself, so it opens at once and always has the theme's colours.
- The media tab has no audio visualiser. It would add constant motion.
