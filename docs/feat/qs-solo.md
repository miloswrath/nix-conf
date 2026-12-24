# Purpose Built Quickshell Config

## What is the goal of this branch
---
The goal of the branch is to create a more custom version of the caelestia quickshell config in isolation to try and build something unqie.

there are features that I like from the caelestia shell that I want to keep but there are also things that I want to change

## Features I want to keep
---
- having a lockscreen with a fetch, notifications, nowplaying, time, and login in the middle
- dedicated notification center
- application launcher - also like the wallpaper switcher with this - none of the other macros are really needed
- gtk widgets (like the wifi one) on at all times - also want them the be collapsable and expand on hover
- workspaces with custom icons for applications
- the top dashboard that appears on hover at the top:
    - i want essentially the same dashboard just styled differently
    - don't need a pfp section
    - every other widget feature should be the same - need to improve the calendar so i can expand on days and add tasks or meetings in a native editor that isn't obstructive
    - keep the media center with lyrics
    - keep custom styled performance section but add button to open btop
    - don't need weather
    - add an open container health section and rss for hackernews
- side thing that slides to open audio and brightness control
- sidebar not top bar

## Things I don't like
---
- random styling of shapes, don't do that
- long build times of caelestia
- the whole screen being wrapped/framed by caelestia, only want to sidebar to live alone pill-shaped
- too much motion in the animations, i like the animations but want them to be snappier and fluid with less motion


  Questions

  Approach
  1. Should I write it from scratch or port caelestia's QML? I recommend a fresh pure-QML config on nixpkgs' quickshell, using caelestia as a
     reference. With no C++ plugin of its own to compile, that should fix the build times. Copied code would also bring its GPL-3 licence.
pure-QML from scratch


  2. When should caelestia go? I recommend keeping it until the new shell has a bar, notifications, launcher, wallpaper and a tested lockscreen,
     then removing it in one commit. The alternative is removing it now and using temporary stand-ins.
once there is a bar and launcher we remove it - the other features are less-important

  3. Should QML edits hot-reload from the repo? I recommend a live symlink to ~/NixOS while developing, then packaging it into the Nix store at the
     end.
agree - hot-reload makes the most sense so i can also make edits
  Look

  4. Should colours be fixed or follow the wallpaper? I recommend fixed Catppuccin Mocha with mauve, matching your GTK and btop themes. Caelestia
     currently generates them from the wallpaper.

catppuccin owith mauve only

  5. What shape language do you want? I recommend a full pill for the sidebar, one shared corner radius everywhere else, and short 120-180 ms fades
     or slides with no bounce or morphing.

full pill, shared corner radius, 110-150ms slides, no bounch

  6. Where does the sidebar go? Left or right edge, every monitor or just one, and should windows reserve space for it? I'd assume left, all
     monitors, space reserved.

     left on every monitor, if multiple monitors, each one only has its own workspaces. add numbers to the pills inside that represent the workspaces so i know their numbers. space reserved like caelestia does

  Features

  7. What are the "gtk widgets"? Do you mean tray icons like nm-applet, or caelestia's own wifi/bluetooth/battery popouts? I'd assume native popouts
     plus a collapsible tray, with icons always visible and details on hover.

include tray icons, wifi, bluetooth and battery - collapsible tray yes. determine the best way to open wifi/ble/battery that's more native to my config

  8. Where should calendar tasks and meetings live? Local only, synced with Google Calendar, or shared with calcurse, which you already have
     enabled? I recommend local .ics files first, which leaves room for sync later.

local ics for now, this will be another feature.

  9. Which containers should the health section show? Local Docker, local Podman, or a remote host? If local, should I enable it as part of this?

enable docker and make sure nothing runs by default and that all containers never run on startup, i must start all containers unless explicitly enabled by me to start at startup (like some type of allowlist)

  10. What happens to the overlapping tools? You also have rofi (apps, emoji, games, music, clipboard), waybar and wlogout. I recommend dropping
      waybar, moving only the app launcher and wallpaper picker into the new shell, and keeping the rest of rofi and wlogout for now.

drop waybar, remove the current app launcher/wallpaper picker and rebuild using qm, keep rofi and wlogout for now but assume they will be removed in favor of quickshell

