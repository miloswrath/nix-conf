import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

PanelWindow {
    id: root

    required property PopoutState popout
    property bool scratchpadOpen: false

    WlrLayershell.namespace: "qs-solo-bar"

    anchors {
        left: true
        top: true
        bottom: true
    }
    // Reaches from the screen edge to where windows begin, but reserves only the
    // bar and the gap before it, since Hyprland adds the gap after it
    implicitWidth: Theme.barWidth + Theme.gap * 2
    exclusiveZone: Theme.barWidth + Theme.gap
    color: "transparent"
    mask: Region {
        item: pill
    }

    IdleInhibitor {
        window: root
        enabled: KeepAlive.enabled
    }

    // The same piece of wallpaper as the desktop behind it. Windows sliding
    // between workspaces pass underneath instead of showing around the bar.
    Wallpaper {
        width: root.screen.width
        height: root.screen.height
        pixelRatio: root.devicePixelRatio
    }

    // Hyprland dims the desktop under an open scratchpad, but not this strip
    Connections {
        function onRawEvent(event: HyprlandEvent): void {
            if (event.name !== "activespecial")
                return;
            const [workspace, monitor] = event.data.split(",");
            if (monitor === root.screen.name)
                root.scratchpadOpen = workspace !== "";
        }

        target: Hyprland
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: root.scratchpadOpen ? Theme.scratchpadDim : 0

        Behavior on opacity {
            Anim {}
        }
    }

    Rectangle {
        id: pill

        anchors.fill: parent
        anchors.margins: Theme.gap
        radius: width / 2
        color: Theme.base

        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: Theme.padding
            anchors.bottomMargin: Theme.padding
            spacing: 4

            Workspaces {
                Layout.alignment: Qt.AlignHCenter
                screen: root.screen
            }

            Item {
                Layout.fillHeight: true
            }

            Tray {
                Layout.alignment: Qt.AlignHCenter
                popout: root.popout
            }

            IconButton {
                Layout.alignment: Qt.AlignHCenter
                icon: Notifs.doNotDisturb ? "\u{f009b}" : "\u{f009a}"
                iconColor: active ? Theme.crust : Notifs.unread > 0 ? Theme.accent : Theme.text
                active: Ui.notificationsOpen
                onClicked: Ui.toggleNotifications()
            }

            IconButton {
                Layout.alignment: Qt.AlignHCenter
                icon: KeepAlive.enabled ? "\u{f04b3}" : "\u{f04b2}"
                active: KeepAlive.enabled
                onClicked: KeepAlive.enabled = !KeepAlive.enabled
            }

            StatusIcon {
                Layout.alignment: Qt.AlignHCenter
                name: "audio"
                popout: root.popout
                icon: Audio.muted ? "\u{f075f}" : "\u{f057e}"
            }

            StatusIcon {
                Layout.alignment: Qt.AlignHCenter
                name: "wifi"
                popout: root.popout
                icon: Wifi.icon
            }

            StatusIcon {
                Layout.alignment: Qt.AlignHCenter
                visible: Bluetooth.defaultAdapter !== null
                name: "bluetooth"
                popout: root.popout
                icon: !Bluetooth.defaultAdapter?.enabled ? "\u{f00b2}" : Bluetooth.devices.values.some(d => d.connected) ? "\u{f00b1}" : "\u{f00af}"
            }

            StatusIcon {
                id: battery

                readonly property UPowerDevice device: UPower.displayDevice
                readonly property int tenths: Math.round((device?.percentage ?? 0) * 10)

                Layout.alignment: Qt.AlignHCenter
                visible: device?.isLaptopBattery ?? false
                name: "battery"
                popout: root.popout
                icon: !UPower.onBattery ? "\u{f0084}" : tenths >= 10 ? "\u{f0079}" : tenths < 1 ? "\u{f008e}" : String.fromCodePoint(0xf0079 + tenths)
                iconColor: active ? Theme.crust : UPower.onBattery && (device?.percentage ?? 1) <= 0.2 ? Theme.red : Theme.text
            }

            SystemClock {
                id: clock

                precision: SystemClock.Minutes
            }

            Label {
                // Follow the locale for 12 or 24 hours
                readonly property bool twelveHour: Qt.locale().timeFormat(Locale.ShortFormat).toLowerCase().includes("a")
                readonly property int hours: twelveHour ? (clock.hours % 12 || 12) : clock.hours

                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 4
                Layout.bottomMargin: 4
                text: `${String(hours).padStart(2, "0")}\n${String(clock.minutes).padStart(2, "0")}`
                color: Theme.accent
                font.pixelSize: Theme.fontLarge
                font.bold: true
                lineHeight: 0.95
            }
        }
    }
}
