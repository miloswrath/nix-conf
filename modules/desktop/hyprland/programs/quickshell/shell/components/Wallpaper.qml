import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.services

// The current wallpaper, crossfading when it changes. Give it the size of the
// screen; the desktop, the strip behind the bar and the lockscreen then match.
Item {
    id: root

    required property ShellScreen screen
    // The scale is 0 until Hyprland has reported it
    readonly property int decodeWidth: screen ? Math.round(screen.width * (Hyprland.monitorFor(screen)?.scale || 1)) : 0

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
        source: root.decodeWidth > 0 ? `file://${Wallpapers.current}` : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Taken from the screen, not from this item: an identical size reuses
        // the decoded image, which is what makes the lockscreen appear at once
        sourceSize: Qt.size(root.decodeWidth, 0)
        opacity: 0

        onStatusChanged: {
            if (status === Image.Ready) {
                if (below.status === Image.Ready) {
                    fade.restart();
                } else {
                    opacity = 1;
                    below.source = source;
                }
            } else if (status === Image.Loading) {
                opacity = 0;
            } else if (status === Image.Error) {
                Wallpapers.reset();
            }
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
