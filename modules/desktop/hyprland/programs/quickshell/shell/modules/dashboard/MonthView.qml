pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components
import qs.services

// Month grid with today's events and tasks below it. Clicking a day opens its note.
ColumnLayout {
    id: root

    property int offset: 0
    readonly property date first: new Date(clock.date.getFullYear(), clock.date.getMonth() + offset, 1)
    readonly property int weekStart: Qt.locale().firstDayOfWeek
    readonly property int lead: (first.getDay() - weekStart + 7) % 7
    readonly property string today: Calendar.key(clock.date)

    spacing: Theme.spacing

    SystemClock {
        id: clock

        precision: SystemClock.Hours
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.offset -= notches.add(event.angleDelta.y)
    }

    Notches {
        id: notches
    }

    DayEvents {
        id: monthEvents

        first: Calendar.key(new Date(root.first.getFullYear(), root.first.getMonth(), 1 - root.lead))
        days: 42
    }

    DayEvents {
        id: todayEvents

        first: root.today
    }

    DayNote {
        id: todayNote

        day: root.today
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
                readonly property bool today: note.day === root.today
                readonly property bool busy: note.tasks.some(task => !task.done) || (monthEvents.byDay[index] ?? []).length > 0

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                radius: Theme.radius
                color: today ? Theme.accent : dayHover.hovered ? Theme.surface0 : "transparent"

                DayNote {
                    id: note

                    day: Calendar.key(day.date)
                }

                Label {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    color: day.today ? Theme.crust : day.date.getMonth() === root.first.getMonth() ? Theme.text : Theme.surface1
                }

                // Bright with open tasks or events, dim with only a finished note
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    visible: day.busy || note.content.trim() !== ""
                    width: 4
                    height: 4
                    radius: 2
                    color: day.today ? Theme.crust : day.busy ? Theme.accent : Theme.overlay0
                }

                HoverHandler {
                    id: dayHover

                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    onTapped: Ui.openDay(note.day)
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.surface0
    }

    ListView {
        id: agenda

        Layout.fillWidth: true
        Layout.preferredHeight: 104
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // Keeps the scroll position when a task is ticked
        model: ScriptModel {
            objectProp: "id"
            values: [...(todayEvents.byDay[0] ?? []).map((event, index) => ({
                        id: `event${index}`,
                        title: event.title,
                        time: event.time || "All day"
                    })), ...todayNote.tasks.map(task => ({
                        id: `task${task.line}`,
                        title: task.title,
                        done: task.done,
                        line: task.line
                    }))]
        }

        delegate: Rectangle {
            id: entry

            required property var modelData
            readonly property bool task: modelData.line !== undefined

            width: ListView.view.width
            implicitHeight: 26
            radius: Theme.radius
            color: entryHover.hovered ? Theme.surface0 : "transparent"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.spacing
                anchors.rightMargin: Theme.spacing
                spacing: Theme.spacing

                Label {
                    text: !entry.task ? "\u{f00ed}" : entry.modelData.done ? "\u{f0132}" : "\u{f0131}"
                    color: entry.modelData.done ? Theme.overlay0 : Theme.accent
                }
                Label {
                    Layout.fillWidth: true
                    text: entry.modelData.title
                    color: entry.modelData.done ? Theme.overlay0 : Theme.text
                    font.strikeout: entry.modelData.done ?? false
                }
                Label {
                    visible: !entry.task
                    text: entry.modelData.time ?? ""
                    color: Theme.subtext0
                    font.pixelSize: Theme.fontSmall
                }
            }

            HoverHandler {
                id: entryHover

                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                onTapped: entry.task ? todayNote.toggle(entry.modelData.line) : Ui.openDay(root.today)
            }
        }

        TextButton {
            anchors.centerIn: parent
            visible: agenda.count === 0
            icon: "\u{f0415}"
            text: "Add a task for today"
            onClicked: Ui.openDay(root.today)
        }
    }
}
