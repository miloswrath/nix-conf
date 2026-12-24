import QtQuick
import QtQuick.Layouts
import qs.config

// Raised box used inside the larger panels
Rectangle {
    id: root

    default property alias content: column.data
    property alias spacing: column.spacing

    implicitWidth: column.implicitWidth + Theme.padding * 2
    implicitHeight: column.implicitHeight + Theme.padding * 2
    radius: Theme.radius
    color: Theme.mantle

    ColumnLayout {
        id: column

        anchors.fill: parent
        anchors.margins: Theme.padding
        spacing: Theme.spacing
    }
}
