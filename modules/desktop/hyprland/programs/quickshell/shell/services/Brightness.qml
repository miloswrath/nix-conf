pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The laptop panel's backlight
Singleton {
    id: root

    property string device: ""
    property int max: 1
    readonly property bool available: device !== ""
    readonly property real value: available ? (parseInt(file.text()) || 0) / max : 0

    // Latest wanted value, so dragging doesn't queue up commands
    property int wanted: -1

    function set(fraction: real): void {
        // Never fully off, the screen would be unreadable
        wanted = Math.round(Math.max(0.01, Math.min(1, fraction)) * max);
        apply();
    }

    function apply(): void {
        if (setter.running || wanted < 0)
            return;
        setter.command = ["brightnessctl", "-q", "-d", device, "set", String(wanted)];
        wanted = -1;
        setter.running = true;
    }

    Process {
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split("\n")[0].split(",");
                if (parts.length >= 5) {
                    root.max = parseInt(parts[4]);
                    root.device = parts[0];
                }
            }
        }
    }

    Process {
        id: setter

        onExited: {
            file.reload();
            root.apply();
        }
    }

    FileView {
        id: file

        path: root.available ? `/sys/class/backlight/${root.device}/brightness` : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }
}
