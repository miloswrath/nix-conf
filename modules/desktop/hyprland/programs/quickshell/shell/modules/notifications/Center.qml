pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// History grouped by app
PanelWindow {
    id: root

    WlrLayershell.namespace: "qs-solo-notifications"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: Ui.notificationsOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    visible: Ui.notificationsOpen || card.opacity > 0
    color: "transparent"
    implicitWidth: 400

    anchors {
        top: true
        right: true
        bottom: true
    }
    margins {
        top: Theme.gap
        right: Theme.gap
        bottom: Theme.gap
    }

    Connections {
        function onNotificationsOpenChanged(): void {
            if (Ui.notificationsOpen)
                root.screen = Ui.focusedScreen;
        }

        target: Ui
    }

    HyprlandFocusGrab {
        active: Ui.notificationsOpen && root.visible
        windows: [root]
        onCleared: Ui.notificationsOpen = false
    }

    Rectangle {
        id: card

        width: parent.width
        height: parent.height
        x: Ui.notificationsOpen ? 0 : Theme.slide
        opacity: Ui.notificationsOpen ? 1 : 0
        radius: Theme.radius
        color: Theme.base
        focus: true
        Keys.onEscapePressed: Ui.notificationsOpen = false

        Behavior on x {
            Anim {}
        }
        Behavior on opacity {
            Anim {}
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Theme.padding
            spacing: Theme.padding

            PanelHeader {
                title: "Notifications"

                IconButton {
                    icon: Notifs.doNotDisturb ? "\u{f009b}" : "\u{f009a}"
                    active: Notifs.doNotDisturb
                    onClicked: Notifs.setDoNotDisturb(!Notifs.doNotDisturb)
                }
                TextButton {
                    visible: Notifs.all.length > 0
                    text: "Clear all"
                    onClicked: Notifs.clear(Notifs.all)
                }
            }

            Label {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: Notifs.all.length === 0
                horizontalAlignment: Text.AlignHCenter
                text: "All caught up"
                color: Theme.overlay0
            }

            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: Notifs.all.length > 0
                clip: true
                contentHeight: groups.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: groups

                    width: parent.width
                    spacing: Theme.padding * 2

                    Repeater {
                        model: Notifs.groups

                        Column {
                            id: group

                            required property var modelData

                            width: groups.width
                            spacing: Theme.spacing

                            RowLayout {
                                width: parent.width

                                Label {
                                    Layout.fillWidth: true
                                    text: group.modelData.app
                                    color: Theme.accent
                                    font.bold: true
                                }
                                TextButton {
                                    text: "Clear"
                                    onClicked: Notifs.clear(group.modelData.items)
                                }
                            }

                            Repeater {
                                model: group.modelData.items

                                NotifCard {
                                    required property Notification modelData

                                    width: group.width
                                    notification: modelData
                                    showApp: false
                                    onActivated: Ui.notificationsOpen = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
