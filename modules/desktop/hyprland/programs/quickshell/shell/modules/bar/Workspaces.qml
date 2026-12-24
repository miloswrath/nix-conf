pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.config
import qs.components

// Occupied workspaces on this monitor, plus the one being shown
Column {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int maxIcons: 3

    function classOf(toplevel: HyprlandToplevel): string {
        return toplevel.wayland?.appId || toplevel.lastIpcObject.class || "";
    }

    spacing: 6

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const list = [...model.values];
            const next = list[list.findIndex(w => w.active) + (event.angleDelta.y < 0 ? 1 : -1)];
            if (next && !cooldown.running) {
                cooldown.start();
                next.activate();
            }
        }
    }

    // One step per notch, and keeps touchpad scrolling under control
    Timer {
        id: cooldown

        interval: 120
    }

    Repeater {
        model: ScriptModel {
            id: model

            values: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === root.monitor && (w.active || w.toplevels.values.length > 0)).sort((a, b) => a.id - b.id)
        }

        Rectangle {
            id: pill

            required property HyprlandWorkspace modelData
            readonly property bool current: modelData.active
            readonly property color foreground: current ? Theme.crust : modelData.urgent ? Theme.red : Theme.text
            readonly property var apps: [...new Set(modelData.toplevels.values.map(t => root.classOf(t)).filter(c => c))]

            width: Theme.itemSize
            height: content.implicitHeight + 14
            radius: width / 2
            color: current ? Theme.accent : hover.hovered ? Theme.surface1 : Theme.surface0

            Behavior on color {
                ColorAnim {}
            }
            Behavior on height {
                Anim {}
            }

            Column {
                id: content

                anchors.centerIn: parent
                spacing: 4

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: pill.modelData.id
                    color: pill.foreground
                    font.bold: true
                }

                Repeater {
                    model: pill.apps.slice(0, root.maxIcons)

                    Item {
                        id: app

                        required property string modelData
                        readonly property string glyph: AppIcons.glyph(modelData)

                        anchors.horizontalCenter: parent?.horizontalCenter
                        width: Theme.iconSize
                        height: Theme.iconSize

                        Label {
                            anchors.centerIn: parent
                            text: app.glyph
                            color: pill.foreground
                            font.pixelSize: Theme.iconSize
                        }

                        IconImage {
                            anchors.fill: parent
                            visible: app.glyph === ""
                            source: visible ? AppIcons.image(app.modelData) : ""
                        }
                    }
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: pill.apps.length > root.maxIcons
                    text: `+${pill.apps.length - root.maxIcons}`
                    color: pill.foreground
                    font.pixelSize: Theme.fontSmall
                }
            }

            HoverHandler {
                id: hover

                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                // workspace_back_and_forth would jump away from the current one
                onTapped: if (!pill.modelData.focused)
                    pill.modelData.activate()
            }
        }
    }
}
