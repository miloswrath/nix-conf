import QtQuick
import qs.config

// Round glyph button used in the bar and in popout headers
Rectangle {
    id: root

    property string icon
    property bool active: false
    property color iconColor: active ? Theme.crust : Theme.text
    readonly property alias hovered: hover.hovered

    signal clicked

    implicitWidth: Theme.itemSize
    implicitHeight: Theme.itemSize
    radius: height / 2
    color: active ? Theme.accent : hovered ? Theme.surface0 : "transparent"

    Behavior on color {
        ColorAnim {}
    }

    Label {
        anchors.centerIn: parent
        text: root.icon
        color: root.iconColor
        font.pixelSize: Theme.iconSize
    }

    HoverHandler {
        id: hover

        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.clicked()
    }
}
