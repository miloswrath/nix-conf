pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.config

Scope {
    id: root

    function lock(): void {
        if (sessionLock.locked)
            return;
        // Replacing the QML while locked could drop the lock, so edits wait
        Quickshell.watchFiles = false;
        sessionLock.locked = true;
        context.begin();
    }

    LockContext {
        id: context

        onUnlocked: {
            sessionLock.locked = false;
            end();
            Quickshell.watchFiles = true;
        }
    }

    WlSessionLock {
        id: sessionLock

        WlSessionLockSurface {
            id: surface

            color: Theme.crust

            LockContent {
                anchors.fill: parent
                context: context
                screen: surface.screen
            }
        }
    }

    // After a crash Hyprland keeps the session locked without a lockscreen.
    // Take over again so the password can be entered.
    Process {
        running: true
        command: ["hyprctl", "-j", "locked"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (/"locked":\s*true/.test(text))
                    root.lock();
            }
        }
    }

    GlobalShortcut {
        appid: "qs-solo"
        name: "lock"
        description: "Lock the session"
        onPressed: root.lock()
    }

    // There is deliberately no unlock here
    IpcHandler {
        function lock(): void {
            root.lock();
        }

        function isLocked(): bool {
            return sessionLock.secure;
        }

        target: "lock"
    }
}
