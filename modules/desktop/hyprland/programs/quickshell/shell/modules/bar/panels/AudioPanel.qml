pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.config
import qs.components
import qs.services
import qs.modules.bar

ColumnLayout {
    id: root

    required property PopoutState popout

    spacing: Theme.spacing

    // App volumes are only needed while the panel is open
    PwObjectTracker {
        objects: Audio.streams
    }

    component Heading: Label {
        Layout.topMargin: Theme.spacing
        color: Theme.accent
        font.bold: true
    }

    component Level: RowLayout {
        id: level

        required property PwNode node
        property string icon
        property string mutedIcon
        property alias wheel: slider.wheel
        readonly property bool muted: node?.audio?.muted ?? false

        Layout.fillWidth: true
        spacing: Theme.spacing

        IconButton {
            icon: level.muted ? level.mutedIcon : level.icon
            iconColor: level.muted ? Theme.overlay0 : Theme.text
            onClicked: Audio.toggleMute(level.node)
        }
        Slider {
            id: slider

            Layout.fillWidth: true
            value: level.node?.audio?.volume ?? 0
            dimmed: level.muted
            onMoved: v => Audio.setVolume(level.node, v)
        }
        Label {
            Layout.preferredWidth: 32
            horizontalAlignment: Text.AlignRight
            text: `${Math.round(slider.shown * 100)}%`
            color: Theme.subtext0
            font.pixelSize: Theme.fontSmall
        }
    }

    component Devices: ListView {
        id: devices

        property var nodes: []
        property PwNode selected: null

        signal picked(node: PwNode)

        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, 136)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: devices.nodes
        }

        delegate: ListRow {
            required property PwNode modelData

            width: ListView.view.width
            icon: highlighted ? "\u{f012c}" : " "
            title: Audio.label(modelData)
            highlighted: modelData === devices.selected
            onClicked: devices.picked(modelData)
        }
    }

    PanelHeader {
        title: "Audio"

        TextButton {
            text: "Volume control"
            onClicked: {
                Launch.run(["pavucontrol"], "");
                root.popout.close();
            }
        }
    }

    Heading {
        text: "Output"
    }
    Level {
        node: Audio.sink
        icon: "\u{f057e}"
        mutedIcon: "\u{f075f}"
    }
    Devices {
        nodes: Audio.outputs
        selected: Audio.sink
        onPicked: node => Audio.setOutput(node)
    }

    Heading {
        text: "Input"
    }
    Label {
        visible: Audio.inputs.length === 0
        text: "No microphone"
        color: Theme.subtext0
    }
    Level {
        visible: Audio.source !== null
        node: Audio.source
        icon: "\u{f036c}"
        mutedIcon: "\u{f036d}"
    }
    Devices {
        nodes: Audio.inputs
        selected: Audio.source
        onPicked: node => Audio.setInput(node)
    }

    Heading {
        visible: Audio.streams.length > 0
        text: "Apps"
    }
    ListView {
        id: streams

        Layout.fillWidth: true
        visible: count > 0
        implicitHeight: Math.min(contentHeight, 220)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        spacing: 4
        model: ScriptModel {
            values: Audio.streams
        }

        delegate: ColumnLayout {
            id: stream

            required property PwNode modelData

            width: ListView.view.width
            spacing: 0

            Label {
                Layout.fillWidth: true
                Layout.leftMargin: Theme.spacing
                text: Audio.streamLabel(stream.modelData)
            }
            Level {
                node: stream.modelData
                // Scrolls the list instead of changing volumes along the way
                wheel: streams.contentHeight <= streams.height
                icon: "\u{f057e}"
                mutedIcon: "\u{f075f}"
            }
        }
    }
}
