import QtQuick
import qs.config

// Horizontal by default, value runs from 0 to 1
Item {
    id: root

    property real value: 0
    property bool vertical: false
    property bool dimmed: false
    // Off inside something that scrolls itself
    property bool wheel: true
    readonly property bool dragging: mouse.pressed
    readonly property real shown: Math.max(0, Math.min(1, dragging ? mouse.wanted : value))

    signal moved(value: real)
    signal released(value: real)

    implicitWidth: vertical ? 20 : 200
    implicitHeight: vertical ? 160 : 20

    Rectangle {
        id: track

        anchors.centerIn: parent
        width: root.vertical ? 8 : parent.width
        height: root.vertical ? parent.height : 8
        radius: Theme.radius
        color: Theme.surface0

        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: root.vertical ? parent.width : parent.width * root.shown
            height: root.vertical ? parent.height * root.shown : parent.height
            radius: Theme.radius
            color: root.dimmed ? Theme.overlay0 : Theme.accent
        }
    }

    MouseArea {
        id: mouse

        property real wanted: 0

        function update(event: MouseEvent): void {
            wanted = Math.max(0, Math.min(1, root.vertical ? 1 - event.y / height : event.x / width));
            root.moved(wanted);
        }

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        onPressed: event => update(event)
        onPositionChanged: event => update(event)
        onReleased: root.released(wanted)
        onWheel: event => {
            event.accepted = root.wheel;
            const steps = root.wheel ? notches.add(event.angleDelta.y) : 0;
            if (steps !== 0)
                root.moved(Math.max(0, Math.min(1, root.value + steps * 0.02)));
        }

        Notches {
            id: notches
        }
    }
}
