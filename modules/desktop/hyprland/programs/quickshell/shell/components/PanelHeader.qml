import QtQuick
import QtQuick.Layouts
import qs.config

RowLayout {
    id: root

    property string title
    default property alias actions: actionRow.data

    Layout.fillWidth: true
    spacing: Theme.spacing

    Label {
        Layout.fillWidth: true
        text: root.title
        font.pixelSize: Theme.fontLarge
        font.bold: true
    }

    RowLayout {
        id: actionRow

        spacing: Theme.spacing
    }
}
