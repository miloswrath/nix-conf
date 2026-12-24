import QtQuick
import qs.config
import qs.services

// The current wallpaper, crossfading when it changes. Give it the size of the
// screen; the desktop and the strip behind the bar then line up exactly.
Item {
    id: root

    property real pixelRatio: 1

    Rectangle {
        anchors.fill: parent
        color: Theme.crust
    }

    // The old image stays underneath until the new one has faded in
    Image {
        id: below

        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize: above.sourceSize
    }

    Image {
        id: above

        anchors.fill: parent
        source: `file://${Wallpapers.current}`
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: root.width * root.pixelRatio
        opacity: 0

        onStatusChanged: {
            if (status === Image.Ready)
                fade.restart();
            else if (status === Image.Loading)
                opacity = 0;
            else if (status === Image.Error)
                Wallpapers.reset();
        }
    }

    SequentialAnimation {
        id: fade

        Anim {
            target: above
            property: "opacity"
            from: 0
            to: 1
        }
        ScriptAction {
            script: below.source = above.source
        }
    }
}
