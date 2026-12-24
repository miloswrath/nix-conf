import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components
import qs.services

RowLayout {
    id: root

    readonly property ServiceUser stats: ServiceUser {
        service: SysStats
    }

    spacing: Theme.padding

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    ColumnLayout {
        Layout.preferredWidth: 1
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Theme.padding

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Item {
                Layout.fillHeight: true
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                text: clock.date.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
                color: Theme.accent
                font.pixelSize: 40
                font.bold: true
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                text: clock.date.toLocaleDateString(Qt.locale(), "dddd, d MMMM")
                color: Theme.subtext0
            }
            Item {
                Layout.fillHeight: true
            }
        }

        Card {
            Layout.fillWidth: true
            spacing: Theme.padding

            Meter {
                icon: "\u{f0ee0}"
                title: "CPU"
                value: SysStats.cpu
                detail: `${Math.round(SysStats.cpu * 100)}%`
            }
            Meter {
                icon: "\u{f035b}"
                title: "Memory"
                value: SysStats.memUsed / SysStats.memTotal
                detail: SysStats.bytes(SysStats.memUsed)
            }
            Meter {
                icon: "\u{f02ca}"
                title: "Storage"
                value: SysStats.diskUsed / SysStats.diskTotal
                detail: `${SysStats.bytes(SysStats.diskTotal - SysStats.diskUsed)} free`
            }
        }
    }

    Card {
        Layout.preferredWidth: 1.3
        Layout.fillWidth: true
        Layout.fillHeight: true

        MonthView {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }

    Card {
        Layout.preferredWidth: 0.9
        Layout.fillWidth: true
        Layout.fillHeight: true

        Item {
            Layout.fillHeight: true
        }
        Cover {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 150
            implicitHeight: 150
            source: Players.active?.trackArtUrl ?? ""
        }
        Label {
            Layout.fillWidth: true
            Layout.topMargin: Theme.spacing
            horizontalAlignment: Text.AlignHCenter
            text: Players.active?.trackTitle || "Nothing playing"
            font.bold: true
        }
        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Players.active?.trackArtist ?? ""
            color: Theme.subtext0
        }
        MediaControls {
            Layout.alignment: Qt.AlignHCenter
            visible: Players.active !== null
            player: Players.active
        }
        Item {
            Layout.fillHeight: true
        }
    }
}
