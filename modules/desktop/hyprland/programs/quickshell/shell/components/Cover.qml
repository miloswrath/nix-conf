import QtQuick
import Quickshell.Widgets
import qs.config

// Album art with the shared corner radius
ClippingRectangle {
    id: root

    property string source

    radius: Theme.radius
    color: Theme.surface0

    Label {
        anchors.centerIn: parent
        visible: image.status !== Image.Ready
        text: "\u{f075a}"
        color: Theme.overlay0
        font.pixelSize: root.width / 3
    }

    Image {
        id: image

        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: 512
        sourceSize.height: 512
    }
}
