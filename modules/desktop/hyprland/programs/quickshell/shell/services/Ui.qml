pragma Singleton

import Quickshell
import Quickshell.Hyprland

// Which of the session-wide panels are open
Singleton {
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null

    property bool launcherOpen: false
    property string launcherMode: "apps"
    property bool notificationsOpen: false
    // Day open in the calendar editor, YYYY-MM-DD
    property string calendarDay: ""

    function toggleLauncher(mode: string): void {
        if (launcherOpen && launcherMode === mode) {
            launcherOpen = false;
            return;
        }
        notificationsOpen = false;
        launcherMode = mode;
        launcherOpen = true;
    }

    // Closing it first moves the window to the current workspace
    function openDay(day: string): void {
        calendarDay = "";
        calendarDay = day;
    }

    function toggleNotifications(): void {
        launcherOpen = false;
        notificationsOpen = !notificationsOpen;
    }
}
