pragma Singleton

import Quickshell
import Quickshell.Hyprland

// Which of the session-wide panels are open
Singleton {
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null

    property bool launcherOpen: false
    property string launcherMode: "apps"
    property bool notificationsOpen: false

    function toggleLauncher(mode: string): void {
        if (launcherOpen && launcherMode === mode) {
            launcherOpen = false;
            return;
        }
        notificationsOpen = false;
        launcherMode = mode;
        launcherOpen = true;
    }

    function toggleNotifications(): void {
        launcherOpen = false;
        notificationsOpen = !notificationsOpen;
    }
}
