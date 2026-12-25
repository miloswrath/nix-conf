import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.modules.background
import qs.modules.bar
import qs.modules.calendar
import qs.modules.dashboard
import qs.modules.launcher
import qs.modules.lock
import qs.modules.notifications
import qs.modules.osd
import qs.services

ShellRoot {
    Variants {
        id: screens

        model: Quickshell.screens

        Scope {
            id: perScreen

            required property ShellScreen modelData
            readonly property alias dashboard: dashboard

            Background {
                screen: perScreen.modelData
            }

            PopoutState {
                id: popoutState
            }

            Bar {
                id: bar

                screen: perScreen.modelData
                popout: popoutState
            }

            PopoutWindow {
                screen: perScreen.modelData
                popout: popoutState
                bar: bar
            }

            Osd {
                screen: perScreen.modelData
            }

            Dashboard {
                id: dashboard

                screen: perScreen.modelData
            }
        }
    }

    Launcher {}
    Popups {}
    Center {}
    Lock {}

    LazyLoader {
        active: Ui.calendarDay !== ""

        DayEditor {}
    }

    GlobalShortcut {
        appid: "qs-solo"
        name: "launcher"
        description: "Open the app launcher"
        onPressed: Ui.toggleLauncher("apps")
    }

    GlobalShortcut {
        appid: "qs-solo"
        name: "notifications"
        description: "Open the notification center"
        onPressed: Ui.toggleNotifications()
    }

    // qs -c solo ipc call shell launcher
    IpcHandler {
        function launcher(): void {
            Ui.toggleLauncher("apps");
        }

        function wallpapers(): void {
            Ui.toggleLauncher("wallpapers");
        }

        function notifications(): void {
            Ui.toggleNotifications();
        }

        function calendar(): void {
            Ui.openDay(Calendar.key(new Date()));
        }

        function dashboard(tab: int): void {
            const target = screens.instances.find(s => s.modelData === Ui.focusedScreen);
            target?.dashboard.show(Math.max(0, Math.min(3, tab)));
        }

        target: "shell"
    }
}
