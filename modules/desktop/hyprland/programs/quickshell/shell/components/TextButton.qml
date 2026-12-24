import QtQuick
import qs.config

Rectangle {
    id: root

    property string text
    property string icon

    signal clicked

    implicitWidth: label.implicitWidth + Theme.padding * 2
    implicitHeight: 28
    radius: Theme.radius
    color: hover.hovered ? Theme.surface1 : Theme.surface0

    Behavior on color {
        ColorAnim {}
    }

    Label {
        id: label

        anchors.centerIn: parent
        text: root.icon ? `${root.icon}  ${root.text}` : root.text
    }

    HoverHandler {
        id: hover

        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
        onTapped: root.clicked()
    }
}
