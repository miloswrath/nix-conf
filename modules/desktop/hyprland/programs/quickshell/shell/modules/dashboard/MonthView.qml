pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components

ColumnLayout {
    id: root

    property int offset: 0
    readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + offset, 1)
    readonly property int weekStart: Qt.locale().firstDayOfWeek
    readonly property int lead: (first.getDay() - weekStart + 7) % 7

    spacing: Theme.spacing

    SystemClock {
        id: clock

        precision: SystemClock.Hours
    }

    WheelHandler {
        onWheel: event => root.offset += event.angleDelta.y < 0 ? 1 : -1
    }

    RowLayout {
        IconButton {
            icon: "\u{f0141}"
            onClicked: root.offset--
        }
        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.first.toLocaleDateString(Qt.locale(), "MMMM yyyy")
            color: Theme.accent
            font.bold: true

            TapHandler {
                onTapped: root.offset = 0
            }
        }
        IconButton {
            icon: "\u{f0142}"
            onClicked: root.offset++
        }
    }

    GridLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 7
        rowSpacing: 2
        columnSpacing: 2

        Repeater {
            model: 7

            Label {
                required property int index

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((root.weekStart + index) % 7, Locale.ShortFormat).slice(0, 2)
                color: Theme.overlay0
                font.pixelSize: Theme.fontSmall
            }
        }

        Repeater {
            model: 42

            Rectangle {
                id: day

                required property int index
                readonly property date date: new Date(root.first.getFullYear(), root.first.getMonth(), 1 - root.lead + index)
                readonly property bool today: date.toDateString() === clock.date.toDateString()

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                radius: Theme.radius
                color: today ? Theme.accent : "transparent"

                Label {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    color: day.today ? Theme.crust : day.date.getMonth() === root.first.getMonth() ? Theme.text : Theme.surface1
                }
            }
        }
    }
}
