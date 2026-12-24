import QtQuick
import QtQuick.Layouts
import qs.config

// Labelled usage bar
ColumnLayout {
    id: root

    property string icon
    property string title
    property string detail
    property real value: 0

    Layout.fillWidth: true
    spacing: 4

    RowLayout {
        spacing: Theme.spacing

        Label {
            text: root.icon
            color: Theme.accent
            font.pixelSize: Theme.iconSize
        }
        Label {
            Layout.fillWidth: true
            text: root.title
        }
        Label {
            text: root.detail
            color: Theme.subtext0
            font.pixelSize: Theme.fontSmall
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 6
        radius: Theme.radius
        color: Theme.surface0

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.value))
            height: parent.height
            radius: Theme.radius
            color: root.value > 0.9 ? Theme.red : Theme.accent

            Behavior on width {
                Anim {
                    duration: Theme.meterDuration
                }
            }
        }
    }
}
