import QtQuick
import qs.config

Rectangle {
    id: root

    property bool checked: false

    signal toggled(on: bool)

    implicitWidth: 38
    implicitHeight: 20
    radius: Theme.radius
    color: checked ? Theme.accent : Theme.surface1

    Behavior on color {
        ColorAnim {}
    }

    Rectangle {
        x: root.checked ? parent.width - width - 3 : 3
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: Theme.radius
        color: root.checked ? Theme.crust : Theme.text

        Behavior on x {
            Anim {}
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.toggled(!root.checked)
    }
}
