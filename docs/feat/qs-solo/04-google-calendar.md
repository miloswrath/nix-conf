# Part 4: Google Calendar

**Result:** Google events show in the dashboard's month view, today's list and the day editor. Read-only: nothing you do in the shell changes Google.

Previous: [Part 3](03-dashboard-and-panels.md).

## How it fits together

```
Google --CalDAV--> vdirsyncer --> ~/.local/share/calendars/google/*.ics --> khal --> dashboard
                   every 15 min
your tasks: ~/notes/calendar/YYYY-MM-DD.md, never leave this machine
```

Already in place:

- `modules/programs/misc/google-calendar` sets up vdirsyncer, its timer and khal. The sync is skipped until you have signed in.
- `shell/components/DayEvents.qml` reads the events through khal, and is empty until there are any.

## Steps

### 1. Rebuild
`sudo nixos-rebuild switch --flake .#Default` installs vdirsyncer and khal.

### 2. Create a Google OAuth client
Google requires your own client. At <https://console.cloud.google.com>, signed in with the account whose calendar you want:

1. Create a project, any name.
2. **APIs & Services > Library:** enable **CalDAV API**. The "Google Calendar API" is a different one and won't work.
3. **Google Auth Platform:** set up the consent screen as a **Personal** app: <https://console.cloud.google.com/auth/overview/personal>. An External app in "Testing" also works, but signs you out every 7 days. Personal can't be changed later and only works for the account that created it.
4. **Google Auth Platform > Clients:** create a client of type **Desktop app**. Copy its ID and secret.

### 3. Save the ID and secret
Outside the repo, so they are never committed. Each command waits for you to paste the value, then press Enter and Ctrl+D:

```sh
umask 077
cat > ~/.config/vdirsyncer/google-client-id
cat > ~/.config/vdirsyncer/google-client-secret
```

### 4. Sign in and sync

```sh
vdirsyncer discover    # opens the browser, then asks to create each local calendar: y
systemctl --user start vdirsyncer
khal list              # should print your events
```

Google asks for full calendar access, vdirsyncer has no read-only option.

## Checks

- [ ] `khal list` shows today's events
- [ ] The dashboard shows them, with dots on the right days
- [ ] An event added on your phone appears within about 20 minutes

## Good to know

- **New Google calendar:** run `vdirsyncer discover` again.
- **Sync stopped:** see `journalctl --user -u vdirsyncer`. If the sign-in expired, delete `~/.local/share/vdirsyncer/google-token` and repeat step 4.
- **Don't edit or delete the `.ics` files.** vdirsyncer syncs both ways and would copy the change to Google. khal is set to read-only for this reason.

## Later: adding events from here

1. Set `khal.readOnly = false` in the module.
2. `khal new -a <calendar> 2026-12-24 15:00 16:00 "Title"` then adds events, and the next sync uploads them.
3. An add button in the day editor can run the same command.
