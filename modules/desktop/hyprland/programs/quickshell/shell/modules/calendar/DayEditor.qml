pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components
import qs.services

// Markdown editor for one day's note, in a normal window. Saves by itself.
// Being part of the shell, it opens without starting a program and always has
// the colours of the current theme. Floats through hyprland/lua/rules.lua.
FloatingWindow {
    id: root

    property string day
    readonly property date date: new Date(`${day}T00:00`)
    // What the file holds, as far as the editor knows
    property string saved

    function load(): void {
        // A new note starts with an empty task, which isn't saved until edited
        saved = note.content || "- [ ] ";
        const cursor = editor.text === "" ? saved.length : editor.cursorPosition;
        editor.text = saved;
        editor.cursorPosition = Math.min(cursor, editor.length);
    }

    function save(): void {
        saveTimer.stop();
        if (editor.text === saved)
            return;
        saved = editor.text;
        note.setText(saved);
    }

    title: `Calendar - ${date.toLocaleDateString(Qt.locale(), "d MMMM yyyy")}`
    color: Theme.base
    implicitWidth: 560
    implicitHeight: 520
    minimumSize: Qt.size(320, 240)

    Component.onCompleted: {
        // Not a binding, the window keeps its day while it closes
        day = Ui.calendarDay;
        load();
        editor.forceActiveFocus();
    }
    Component.onDestruction: save()
    onClosed: Ui.calendarDay = ""

    Connections {
        function onCalendarDayChanged(): void {
            root.save();
        }

        target: Ui
    }

    Timer {
        id: saveTimer

        interval: 400
        onTriggered: root.save()
    }

    DayNote {
        id: note

        day: root.day
        blockWrites: true
        // Changed elsewhere, like a task ticked in the dashboard
        onContentChanged: {
            if (editor.text === root.saved && content !== root.saved)
                root.load();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.padding
        spacing: Theme.padding

        PanelHeader {
            title: root.date.toLocaleDateString(Qt.locale(), "dddd, d MMMM")

            Label {
                visible: note.tasks.length > 0
                text: `${note.tasks.filter(task => task.done).length}/${note.tasks.length} done`
                color: Theme.subtext0
                font.pixelSize: Theme.fontSmall
            }
        }

        DayEvents {
            id: events

            first: root.day
        }

        Card {
            Layout.fillWidth: true
            visible: repeater.count > 0

            Repeater {
                id: repeater

                model: events.byDay[0] ?? []

                RowLayout {
                    id: event

                    required property var modelData

                    spacing: Theme.spacing

                    Label {
                        text: event.modelData.time || "All day"
                        color: Theme.accent
                    }
                    Label {
                        Layout.fillWidth: true
                        text: event.modelData.title
                    }
                    Label {
                        Layout.maximumWidth: 160
                        text: event.modelData.location
                        color: Theme.subtext0
                        font.pixelSize: Theme.fontSmall
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Theme.radius
            color: Theme.mantle

            ScrollView {
                anchors.fill: parent
                anchors.margins: Theme.padding
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                MarkdownEdit {
                    id: editor

                    onTextChanged: {
                        if (text !== root.saved)
                            saveTimer.restart();
                    }
                    Keys.onEscapePressed: Ui.calendarDay = ""
                }
            }
        }
    }
}
