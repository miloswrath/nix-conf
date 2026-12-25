pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.config
import qs.components

// Collapsed to a chevron, expands upwards while hovered or while a menu is open
Column {
    id: root

    required property PopoutState popout
    readonly property bool expanded: hover.hovered || popout.current === "tray"

    visible: SystemTray.items.values.length > 0

    HoverHandler {
        id: hover
    }

    Item {
        id: clipArea

        width: Theme.itemSize
        height: root.expanded ? items.implicitHeight : 0
        clip: true

        Behavior on height {
            Anim {}
        }

        Column {
            id: items

            anchors.bottom: parent.bottom

            Repeater {
                model: SystemTray.items

                Rectangle {
                    id: entry

                    required property SystemTrayItem modelData

                    function openMenu(): void {
                        root.popout.toggle("tray", mapToItem(null, 0, height / 2).y, modelData);
                    }

                    width: Theme.itemSize
                    height: Theme.itemSize
                    radius: width / 2
                    color: itemHover.hovered ? Theme.surface0 : "transparent"

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: Theme.iconSize
                        // Ignore changing tray pixmaps once the collapse animation ends.
                        source: clipArea.height > 0 ? entry.modelData.icon : ""
                    }

                    HoverHandler {
                        id: itemHover

                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        acceptedButtons: Qt.LeftButton
                        onTapped: {
                            if (entry.modelData.onlyMenu)
                                entry.openMenu();
                            else
                                entry.modelData.activate();
                        }
                    }

                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onTapped: if (entry.modelData.hasMenu)
                            entry.openMenu()
                    }
                }
            }
        }
    }

    IconButton {
        icon: root.expanded ? "\u{f0140}" : "\u{f0143}"
        iconColor: Theme.subtext0
    }
}
