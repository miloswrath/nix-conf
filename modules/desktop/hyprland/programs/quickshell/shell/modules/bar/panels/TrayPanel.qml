pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.components
import qs.modules.bar

// A tray item's own menu, drawn in the shell's style
ColumnLayout {
    id: root

    required property PopoutState popout

    // Open submenus, outermost first. Parents stay loaded so their entries live on.
    property var stack: []

    spacing: Theme.spacing

    Connections {
        function onTrayItemChanged(): void {
            root.stack = [];
        }

        target: root.popout
    }

    PanelHeader {
        title: root.stack.length > 0 ? root.stack[root.stack.length - 1].text : (root.popout.trayItem?.tooltipTitle || root.popout.trayItem?.title || root.popout.trayItem?.id || "")

        IconButton {
            visible: root.stack.length > 0
            icon: "\u{f0141}"
            onClicked: root.stack = root.stack.slice(0, -1)
        }
    }

    Repeater {
        model: [root.popout.trayItem?.menu ?? null, ...root.stack]

        ColumnLayout {
            id: level

            required property var modelData
            required property int index

            Layout.fillWidth: true
            visible: index === root.stack.length
            spacing: 0

            QsMenuOpener {
                id: opener

                menu: level.modelData
            }

            Repeater {
                model: opener.children

                Item {
                    id: entry

                    required property QsMenuEntry modelData

                    Layout.fillWidth: true
                    implicitHeight: modelData.isSeparator ? 9 : row.implicitHeight

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 1
                        visible: entry.modelData.isSeparator
                        color: Theme.surface0
                    }

                    ListRow {
                        id: row

                        width: parent.width
                        visible: !entry.modelData.isSeparator
                        enabled: entry.modelData.enabled
                        icon: entry.modelData.checkState === Qt.Checked ? "\u{f012c}" : ""
                        title: entry.modelData.text
                        detail: entry.modelData.hasChildren ? "\u{f0142}" : ""
                        onClicked: {
                            if (entry.modelData.hasChildren) {
                                root.stack = [...root.stack, entry.modelData];
                            } else {
                                entry.modelData.triggered();
                                root.popout.close();
                            }
                        }
                    }
                }
            }
        }
    }
}
