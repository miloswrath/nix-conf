pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// Audio and brightness, slides out from the right edge on hover or when a
// value changes. Collapsed, only a thin strip of the window takes the pointer.
PanelWindow {
    id: root

    property bool flashing: false
    property bool settled: false
    readonly property bool open: hover.hovered || flashing || linger.running || [volume, mic, brightness].some(s => s.dragging)

    function flash(): void {
        if (settled && screen === Ui.focusedScreen) {
            flashing = true;
            flashTimer.restart();
        }
    }

    WlrLayershell.namespace: "qs-solo-osd"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    anchors.right: true
    implicitWidth: card.width + Theme.gap
    implicitHeight: card.height
    mask: Region {
        item: root.open ? full : strip
    }

    Item {
        id: strip

        anchors.right: parent.right
        width: 2
        height: parent.height
    }
    Item {
        id: full

        anchors.fill: parent
    }

    HoverHandler {
        id: hover

        onHoveredChanged: {
            if (hovered)
                linger.stop();
            else
                linger.restart();
        }
    }
    Timer {
        id: linger

        interval: Theme.hoverCloseDelay
    }
    Timer {
        id: flashTimer

        interval: 1500
        onTriggered: root.flashing = false
    }
    // Values arriving during startup are not changes
    Timer {
        running: true
        interval: 2000
        onTriggered: root.settled = true
    }

    Connections {
        function onVolumeChanged(): void {
            root.flash();
        }
        function onMutedChanged(): void {
            root.flash();
        }
        function onMicMutedChanged(): void {
            root.flash();
        }

        target: Audio
    }
    Connections {
        function onValueChanged(): void {
            root.flash();
        }

        target: Brightness
    }

    component Control: ColumnLayout {
        id: control

        property alias icon: button.icon
        property alias value: slider.value
        property alias dimmed: slider.dimmed
        readonly property alias dragging: slider.dragging

        signal moved(value: real)
        signal iconClicked

        spacing: 4

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: Math.round(slider.shown * 100)
            color: Theme.subtext0
            font.pixelSize: Theme.fontSmall
        }
        Slider {
            id: slider

            Layout.alignment: Qt.AlignHCenter
            vertical: true
            onMoved: v => control.moved(v)
        }
        IconButton {
            id: button

            Layout.alignment: Qt.AlignHCenter
            onClicked: control.iconClicked()
        }
    }

    Rectangle {
        id: card

        width: row.implicitWidth + Theme.padding * 2
        height: row.implicitHeight + Theme.padding * 2
        x: root.open ? 0 : root.width
        opacity: root.open ? 1 : 0
        radius: Theme.radius
        color: Theme.base

        Behavior on x {
            Anim {}
        }
        Behavior on opacity {
            Anim {}
        }

        RowLayout {
            id: row

            anchors.centerIn: parent
            spacing: Theme.spacing

            Control {
                id: volume

                icon: Audio.muted ? "\u{f075f}" : "\u{f057e}"
                value: Audio.volume
                dimmed: Audio.muted
                onMoved: v => Audio.setVolume(Audio.sink, v)
                onIconClicked: Audio.toggleMute(Audio.sink)
            }
            Control {
                id: mic

                icon: Audio.micMuted ? "\u{f036d}" : "\u{f036c}"
                value: Audio.micVolume
                dimmed: Audio.micMuted
                onMoved: v => Audio.setVolume(Audio.source, v)
                onIconClicked: Audio.toggleMute(Audio.source)
            }
            Control {
                id: brightness

                visible: Brightness.available
                icon: "\u{f00df}"
                value: Brightness.value
                onMoved: v => Brightness.set(v)
            }
        }
    }
}
