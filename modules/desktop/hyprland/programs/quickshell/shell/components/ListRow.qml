import QtQuick
import QtQuick.Layouts
import qs.config

// One clickable line: icon, title, optional detail on the right
Rectangle {
    id: root

    property string icon
    property string title
    property string detail
    property bool highlighted: false

    signal clicked

    implicitWidth: Theme.popoutWidth
    implicitHeight: 34
    radius: Theme.radius
    color: hover.hovered && enabled ? Theme.surface0 : "transparent"
    opacity: enabled ? 1 : 0.5

    Behavior on color {
        ColorAnim {}
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing
        anchors.rightMargin: Theme.spacing
        spacing: Theme.spacing

        Label {
            visible: text !== ""
            text: root.icon
            color: root.highlighted ? Theme.accent : Theme.subtext0
            font.pixelSize: Theme.iconSize
        }

        Label {
            Layout.fillWidth: true
            text: root.title
            color: root.highlighted ? Theme.accent : Theme.text
        }

        Label {
            visible: text !== ""
            text: root.detail
            color: Theme.subtext0
            font.pixelSize: Theme.fontSmall
        }
    }

    HoverHandler {
        id: hover

        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.clicked()
    }
}
