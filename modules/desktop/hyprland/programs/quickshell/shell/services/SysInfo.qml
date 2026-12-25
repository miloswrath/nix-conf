pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Facts about the machine for the lockscreen
Singleton {
    readonly property string user: Quickshell.env("USER")
    readonly property string host: hostname.text().trim()
    readonly property string kernel: release.text().trim()
    readonly property string os: (osRelease.text().match(/^PRETTY_NAME="?([^"\n]*)/m) ?? ["", "NixOS"])[1]
    readonly property string uptime: {
        clock.minutes; // re-read every minute
        uptimeFile.reload();
        const s = parseFloat(uptimeFile.text()) || 0;
        const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
        return [d ? `${d}d` : "", h ? `${h}h` : "", `${m}m`].filter(x => x).join(" ");
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    FileView {
        id: hostname

        path: "/proc/sys/kernel/hostname"
        blockLoading: true
    }
    FileView {
        id: release

        path: "/proc/sys/kernel/osrelease"
        blockLoading: true
    }
    FileView {
        id: osRelease

        path: "/etc/os-release"
        blockLoading: true
    }
    FileView {
        id: uptimeFile

        path: "/proc/uptime"
        blockAllReads: true
    }
}
