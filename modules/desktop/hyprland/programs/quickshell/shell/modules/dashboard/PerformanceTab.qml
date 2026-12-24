import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.config
import qs.components
import qs.services

GridLayout {
    id: root

    readonly property ServiceUser stats: ServiceUser {
        service: SysStats
    }
    readonly property UPowerDevice battery: UPower.displayDevice

    function degrees(t: real): string {
        return t > 0 ? `${Math.round(t)}°C` : "";
    }

    columns: 2
    rowSpacing: Theme.padding
    columnSpacing: Theme.padding

    Card {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1

        Meter {
            icon: "\u{f0ee0}"
            title: "CPU"
            value: SysStats.cpu
            detail: [root.degrees(SysStats.cpuTemp), `${Math.round(SysStats.cpu * 100)}%`].filter(t => t).join("  ")
        }
        Sparkline {
            Layout.fillWidth: true
            Layout.fillHeight: true
            values: SysStats.cpuHistory
            interval: SysStats.interval
            max: 1
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1

        RowLayout {
            spacing: Theme.spacing

            Label {
                text: "\u{f0200}"
                color: Theme.accent
                font.pixelSize: Theme.iconSize
            }
            Label {
                Layout.fillWidth: true
                text: "Network"
            }
            Label {
                text: `\u{f01da} ${SysStats.bytes(SysStats.down)}/s   \u{f0552} ${SysStats.bytes(SysStats.up)}/s`
                color: Theme.subtext0
                font.pixelSize: Theme.fontSmall
            }
        }
        Sparkline {
            Layout.fillWidth: true
            Layout.fillHeight: true
            values: SysStats.netHistory
            interval: SysStats.interval
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        spacing: Theme.padding

        Meter {
            icon: "\u{f035b}"
            title: "Memory"
            value: SysStats.memUsed / SysStats.memTotal
            detail: `${SysStats.bytes(SysStats.memUsed)} of ${SysStats.bytes(SysStats.memTotal)}`
        }
        Meter {
            icon: "\u{f02ca}"
            title: "Storage"
            value: SysStats.diskUsed / SysStats.diskTotal
            detail: [root.degrees(SysStats.driveTemp), `${SysStats.bytes(SysStats.diskUsed)} of ${SysStats.bytes(SysStats.diskTotal)}`].filter(t => t).join("  ")
        }
        Item {
            Layout.fillHeight: true
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        spacing: Theme.padding

        Meter {
            visible: SysStats.gpuMaxClock > 0
            icon: "\u{f08ae}"
            title: "GPU clock"
            value: SysStats.gpuClock / Math.max(1, SysStats.gpuMaxClock)
            detail: `${SysStats.gpuClock} MHz`
        }
        Meter {
            visible: root.battery?.isLaptopBattery ?? false
            icon: "\u{f0079}"
            title: "Battery"
            value: root.battery?.percentage ?? 0
            detail: `${Math.abs(root.battery?.changeRate ?? 0).toFixed(1)} W  ${Math.round((root.battery?.percentage ?? 0) * 100)}%`
        }
        Item {
            Layout.fillHeight: true
        }
        RowLayout {
            Label {
                Layout.fillWidth: true
                text: SysStats.fan > 0 ? `\u{f0210}  ${SysStats.fan} RPM` : "\u{f0210}  Fan off"
                color: Theme.subtext0
            }
            TextButton {
                icon: "\u{f018d}"
                text: "Open btop"
                onClicked: Launch.terminal(["btop"])
            }
        }
    }
}
