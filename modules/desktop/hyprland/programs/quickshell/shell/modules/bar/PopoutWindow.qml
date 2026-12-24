pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.components
import "panels"

// The one popout surface for a screen. It slides out from beside the bar.
PanelWindow {
    id: root

    required property PopoutState popout
    required property var bar
    readonly property bool open: popout.current !== ""

    // Kept while fading out, after current has been cleared
    property string shown: ""

    WlrLayershell.namespace: "qs-solo-popout"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: popout.pinned ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        left: true
        top: true
    }
    margins {
        left: Theme.barWidth + Theme.gap * 2
        top: Math.max(Theme.gap, Math.min(popout.centerY - implicitHeight / 2, screen.height - implicitHeight - Theme.gap))
    }
    implicitWidth: card.width
    implicitHeight: Math.max(1, card.height)
    color: "transparent"
    visible: open || card.opacity > 0

    Connections {
        function onCurrentChanged(): void {
            if (root.popout.current !== "")
                root.shown = root.popout.current;
        }

        target: root.popout
    }

    onVisibleChanged: {
        if (!visible) {
            shown = "";
            popout.panelHovered = false;
        }
    }

    HyprlandFocusGrab {
        active: root.popout.pinned && root.visible
        windows: [root, root.bar]
        onCleared: root.popout.close()
    }

    Rectangle {
        id: card

        width: Theme.popoutWidth + Theme.padding * 2
        height: (loader.item?.implicitHeight ?? 0) + Theme.padding * 2
        x: root.open ? 0 : -Theme.slide
        opacity: root.open ? 1 : 0
        radius: Theme.radius
        color: Theme.base
        focus: true

        Keys.onEscapePressed: root.popout.close()

        Behavior on x {
            Anim {}
        }
        Behavior on opacity {
            Anim {}
        }

        HoverHandler {
            onHoveredChanged: root.popout.panelHovered = hovered
        }

        Loader {
            id: loader

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: Theme.padding
            }
            focus: true
            sourceComponent: {
                switch (root.shown) {
                case "audio":
                    return audio;
                case "wifi":
                    return wifi;
                case "bluetooth":
                    return bluetooth;
                case "battery":
                    return battery;
                case "tray":
                    return tray;
                default:
                    return null;
                }
            }
        }

        Component {
            id: audio

            AudioPanel {
                popout: root.popout
            }
        }
        Component {
            id: wifi

            WifiPanel {
                popout: root.popout
            }
        }
        Component {
            id: bluetooth

            BluetoothPanel {}
        }
        Component {
            id: battery

            BatteryPanel {}
        }
        Component {
            id: tray

            TrayPanel {
                popout: root.popout
            }
        }
    }
}
